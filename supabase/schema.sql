--
-- PostgreSQL database dump
--


-- Dumped from database version 17.12
-- Dumped by pg_dump version 17.10

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: teddy; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA teddy;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: teddy_kv; Type: TABLE; Schema: teddy; Owner: -
--

CREATE TABLE teddy.teddy_kv (
    key text NOT NULL,
    value jsonb NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);
ALTER TABLE ONLY teddy.teddy_kv ALTER COLUMN key SET (pg_attver=504086256);
ALTER TABLE ONLY teddy.teddy_kv ALTER COLUMN value SET (pg_attver=504086256);
ALTER TABLE ONLY teddy.teddy_kv ALTER COLUMN updated_at SET (pg_attver=504086256);


--
-- Name: teddy_queue; Type: TABLE; Schema: teddy; Owner: -
--

CREATE TABLE teddy.teddy_queue (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    text text NOT NULL,
    status text DEFAULT 'wait'::text NOT NULL,
    result text DEFAULT ''::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    ok boolean DEFAULT false NOT NULL,
    conv text DEFAULT ''::text NOT NULL,
    CONSTRAINT teddy_queue_status_check CHECK ((status = ANY (ARRAY['wait'::text, 'confirm'::text, 'run'::text, 'done'::text, 'cancel'::text, 'error'::text])))
);
ALTER TABLE ONLY teddy.teddy_queue ALTER COLUMN id SET (pg_attver=504102232);
ALTER TABLE ONLY teddy.teddy_queue ALTER COLUMN text SET (pg_attver=504102232);
ALTER TABLE ONLY teddy.teddy_queue ALTER COLUMN status SET (pg_attver=504102232);
ALTER TABLE ONLY teddy.teddy_queue ALTER COLUMN result SET (pg_attver=504102232);
ALTER TABLE ONLY teddy.teddy_queue ALTER COLUMN created_at SET (pg_attver=504102232);
ALTER TABLE ONLY teddy.teddy_queue ALTER COLUMN updated_at SET (pg_attver=504102232);
ALTER TABLE ONLY teddy.teddy_queue ALTER COLUMN ok SET (pg_attver=504102232);
ALTER TABLE ONLY teddy.teddy_queue ALTER COLUMN conv SET (pg_attver=504102232);


--
-- Name: teddy_kv teddy_kv_pkey; Type: CONSTRAINT; Schema: teddy; Owner: -
--

ALTER TABLE ONLY teddy.teddy_kv
    ADD CONSTRAINT teddy_kv_pkey PRIMARY KEY (key);


--
-- Name: teddy_queue teddy_queue_pkey; Type: CONSTRAINT; Schema: teddy; Owner: -
--

ALTER TABLE ONLY teddy.teddy_queue
    ADD CONSTRAINT teddy_queue_pkey PRIMARY KEY (id);


--
-- Name: teddy_kv; Type: ROW SECURITY; Schema: teddy; Owner: -
--

ALTER TABLE teddy.teddy_kv ENABLE ROW LEVEL SECURITY;

--
-- Name: teddy_queue; Type: ROW SECURITY; Schema: teddy; Owner: -
--

ALTER TABLE teddy.teddy_queue ENABLE ROW LEVEL SECURITY;

--
-- Name: SCHEMA teddy; Type: ACL; Schema: -; Owner: -
--

GRANT USAGE ON SCHEMA teddy TO service_role;


--
-- Name: TABLE teddy_kv; Type: ACL; Schema: teddy; Owner: -
--

GRANT ALL ON TABLE teddy.teddy_kv TO service_role;


--
-- Name: TABLE teddy_queue; Type: ACL; Schema: teddy; Owner: -
--

GRANT ALL ON TABLE teddy.teddy_queue TO service_role;


--
-- Name: DEFAULT PRIVILEGES FOR SEQUENCES; Type: DEFAULT ACL; Schema: teddy; Owner: -
--

ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA teddy GRANT ALL ON SEQUENCES TO service_role;


--
-- Name: DEFAULT PRIVILEGES FOR TABLES; Type: DEFAULT ACL; Schema: teddy; Owner: -
--

ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA teddy GRANT ALL ON TABLES TO service_role;


--
-- PostgreSQL database dump complete
--


