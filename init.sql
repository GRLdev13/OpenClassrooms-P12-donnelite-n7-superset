\getenv pass BI_PASS
CREATE ROLE lecteur LOGIN PASSWORD :'pass';
REVOKE ALL ON DATABASE bi FROM PUBLIC;
GRANT CONNECT ON DATABASE bi TO lecteur;
REVOKE ALL ON SCHEMA public FROM PUBLIC;
CREATE SCHEMA reporting;
CREATE TABLE public.flux(mois text, canal text, dossiers int);
INSERT INTO public.flux VALUES
('2026-01','API',320),('2026-01','CSV',180),
('2026-02','API',410),('2026-02','CSV',190),
('2026-03','API',480),('2026-03','CSV',220),
('2026-04','API',550),('2026-04','CSV',250),
('2026-05','API',640),('2026-05','CSV',260),
('2026-06','API',700),('2026-06','CSV',300);
CREATE VIEW reporting.activite AS SELECT mois, canal, dossiers FROM public.flux;
GRANT USAGE ON SCHEMA reporting TO lecteur;
GRANT SELECT ON reporting.activite TO lecteur;
ALTER ROLE lecteur SET statement_timeout='15s';
