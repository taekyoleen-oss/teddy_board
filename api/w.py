"""웹 주소(Vercel)의 함수. PC 가 꺼져 있을 때 화면과 PC 없이 되는 기능(일정·메일 목록·뉴스·시세·날씨·지도·메모·할일·위젯)을 맡는다.
PC 와 같은 server.py 를 불러 쓰고, 대시는 공용 저장소(Supabase)에 둔다. 채팅은 대기열에 맡겼다가 PC 가 켜지면 처리한다."""
import concurrent.futures
import json
import sys
import time
from pathlib import Path
from urllib.parse import parse_qs, urlencode, urlsplit

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
import server  # noqa: E402

STATIC = ("/", "/widgets.js", "/icon.png", "/manifest.json", "/map")
WEB_GET = {"/api/auth", "/api/dash", "/api/news", "/api/quotes", "/api/stocks", "/api/stocks/search", "/api/weather",
           "/api/where", "/api/place", "/api/geo", "/api/market", "/api/conversations", "/api/jobs"}
WEB_POST = {"/api/login", "/api/dash", "/api/send", "/api/webq", "/api/refresh"}
loaded = {}  # 이번 요청에서 저장소에서 읽은 대시 부분(JSON). 바뀐 부분만 다시 쓴다


def load_dash():
    for row in server.sb("GET", "teddy_kv?select=key,value"):
        if row["key"] in server.KV_KEYS:
            server.dash[row["key"]] = row["value"]
            loaded[row["key"]] = json.dumps(row["value"], ensure_ascii=False, sort_keys=True)


def save_dash():
    now = server.datetime.datetime.now(server.datetime.timezone.utc).isoformat()
    rows = [{"key": k, "value": server.dash[k], "updated_at": now} for k in server.KV_KEYS
            if json.dumps(server.dash[k], ensure_ascii=False, sort_keys=True) != loaded.get(k)]
    if rows:
        server.sb("POST", "teddy_kv?on_conflict=key", rows, "resolution=merge-duplicates")


def live_feed():
    """일정은 iCal, 메일은 IMAP 으로 바로 읽는다. 분류·요약은 PC 가 켜져 있을 때만 만든다"""
    with concurrent.futures.ThreadPoolExecutor(2) as pool:
        events, mail = pool.submit(server.calendar_events), pool.submit(server.read_mail)
        feed = {"events": [], "mail": [], "updated": time.time(), "error": ""}
        try:
            feed["events"] = events.result() or []
            feed["mail"] = (mail.result() or ([], {}))[0]
        except (OSError, ValueError, KeyError, server.imaplib.IMAP4.error) as err:
            feed["error"] = f"일정·메일을 읽지 못했습니다: {err}"
    return feed


server.save_dash = save_dash  # 대시를 고치는 PC 코드가 파일 대신 저장소에 쓴다
server.write_likes = lambda likes: None  # 관심사 파일은 PC(드라이브)에만 있다


class handler(server.Handler):
    def public(self):
        return True

    def local(self):
        return False

    def allowed(self):
        origin = self.headers.get("Origin")
        return origin is None or origin in server.WEB_ORIGINS

    def route(self, parent, allowed):
        url = urlsplit(self.path)
        query = parse_qs(url.query)
        path = query.pop("p", [url.path])[0]  # vercel.json 이 원래 주소를 p 로 넘긴다
        path = "/api/" + path[3:] if path.startswith("/w/") else path  # 화면은 PC 가 꺼지면 /api/ 대신 /w/ 로 부른다
        self.path = path + ("?" + urlencode(query, doseq=True) if query else "")
        if not self.allowed():
            return self.fail(403, "허용되지 않은 주소입니다")
        if path in STATIC or path.startswith(("/img/", "/outfit/")):
            return parent()
        if path not in allowed:
            return self.send_json({"error": "PC 가 꺼져 있어 지금은 쓸 수 없습니다", "offline": True}, 503)
        if path not in ("/api/auth", "/api/login") and not self.authed():
            return self.fail(401, "비밀번호가 필요합니다")
        try:
            if path in ("/api/dash", "/api/send"):
                load_dash()
            if path == "/api/dash" and parent == super().do_GET:
                server.dash["feed"] = live_feed()
            if path == "/api/send":
                text = str(json.loads(self.read_body()).get("text") or "").strip()
                if not text:
                    return self.fail(400, "보낼 내용이 없습니다 (PC 가 꺼져 있을 때는 파일을 올릴 수 없습니다)")
                row = server.webq_add(text)
                return self.send_json({"id": None, "queued": "web", "webq": row["id"]})
            if path in ("/api/conversations", "/api/jobs"):
                return self.send_json([])
            if path == "/api/refresh":
                return self.send_json({"ok": True})
        except OSError as err:
            return self.fail(502, f"공용 저장소에 닿지 못했습니다: {err}")
        parent()

    def do_GET(self):
        self.route(super().do_GET, WEB_GET)

    def do_POST(self):
        self.route(super().do_POST, WEB_POST)
