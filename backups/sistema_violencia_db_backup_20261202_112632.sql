--
-- PostgreSQL database dump
--

\restrict YBpdYiC1G38jStVgSDwqII32Zpx3hQ4xVIrzlQwZtg1EIuc4DMsFh5xg7FsBGdf

-- Dumped from database version 18.4
-- Dumped by pg_dump version 18.4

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
-- Name: canalnotificacion; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.canalnotificacion AS ENUM (
    'WEBSOCKET',
    'EMAIL'
);


--
-- Name: estadoalerta; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.estadoalerta AS ENUM (
    'ACTIVA',
    'CONFIRMADA',
    'DESCARTADA',
    'CERRADA'
);


--
-- Name: estadocamara; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.estadocamara AS ENUM (
    'CONECTADA',
    'DESCONECTADA',
    'ERROR',
    'RECONECTANDO'
);


--
-- Name: estadoincidente; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.estadoincidente AS ENUM (
    'PENDIENTE',
    'EN_REVISION',
    'CONFIRMADO',
    'DESCARTADO',
    'CERRADO'
);


--
-- Name: nivelriesgo; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.nivelriesgo AS ENUM (
    'BAJO',
    'MEDIO',
    'ALTO',
    'CRITICO'
);


--
-- Name: prioridadalerta; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.prioridadalerta AS ENUM (
    'BAJA',
    'MEDIA',
    'ALTA',
    'CRITICA'
);


--
-- Name: rolusuario; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.rolusuario AS ENUM (
    'ADMINISTRADOR',
    'SEGURIDAD',
    'SUPERVISOR'
);


--
-- Name: tipoevidencia; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.tipoevidencia AS ENUM (
    'IMAGEN',
    'VIDEO'
);


--
-- Name: tipofuentecamara; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.tipofuentecamara AS ENUM (
    'WEBCAM',
    'MP4',
    'RTSP'
);


--
-- Name: tipoincidente; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.tipoincidente AS ENUM (
    'CAIDA',
    'POSIBLE_AGRESION',
    'MOVIMIENTO_BRUSCO',
    'PERSONA_INMOVIL',
    'POSIBLE_SOLICITUD_AUXILIO',
    'OTRO_EVENTO_SOSPECHOSO'
);


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: alertas; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.alertas (
    id integer NOT NULL,
    incidente_id integer NOT NULL,
    mensaje text NOT NULL,
    prioridad public.prioridadalerta NOT NULL,
    estado public.estadoalerta NOT NULL,
    fecha_creacion timestamp with time zone DEFAULT now() NOT NULL,
    fecha_confirmacion timestamp with time zone,
    fecha_cierre timestamp with time zone,
    usuario_gestion_id integer
);


--
-- Name: alertas_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.alertas_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: alertas_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.alertas_id_seq OWNED BY public.alertas.id;


--
-- Name: auditoria; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.auditoria (
    id integer NOT NULL,
    usuario_id integer,
    accion character varying(50) NOT NULL,
    entidad character varying(50) NOT NULL,
    entidad_id integer,
    detalles text,
    ip_origen character varying(45),
    fecha_hora timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: auditoria_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.auditoria_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: auditoria_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.auditoria_id_seq OWNED BY public.auditoria.id;


--
-- Name: camaras; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.camaras (
    id integer NOT NULL,
    nombre character varying(100) NOT NULL,
    ubicacion character varying(150) NOT NULL,
    rtsp_url character varying(500) NOT NULL,
    tipo_fuente public.tipofuentecamara NOT NULL,
    estado public.estadocamara NOT NULL,
    activa boolean NOT NULL,
    fps integer NOT NULL,
    resolucion character varying(20),
    fecha_registro timestamp with time zone DEFAULT now() NOT NULL,
    fecha_actualizacion timestamp with time zone
);


--
-- Name: camaras_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.camaras_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: camaras_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.camaras_id_seq OWNED BY public.camaras.id;


--
-- Name: evidencias; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.evidencias (
    id integer NOT NULL,
    incidente_id integer NOT NULL,
    tipo_archivo public.tipoevidencia NOT NULL,
    ruta_archivo character varying(500) NOT NULL,
    tamano_bytes bigint,
    hash_sha256 character varying(64),
    fecha_creacion timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: evidencias_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.evidencias_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: evidencias_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.evidencias_id_seq OWNED BY public.evidencias.id;


--
-- Name: incidentes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.incidentes (
    id integer NOT NULL,
    camara_id integer,
    tipo public.tipoincidente NOT NULL,
    descripcion text,
    nivel_riesgo public.nivelriesgo NOT NULL,
    confianza double precision NOT NULL,
    fecha_hora timestamp with time zone DEFAULT now() NOT NULL,
    estado public.estadoincidente NOT NULL,
    usuario_asignado_id integer,
    es_simulado boolean NOT NULL
);


--
-- Name: incidentes_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.incidentes_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: incidentes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.incidentes_id_seq OWNED BY public.incidentes.id;


--
-- Name: notificaciones; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.notificaciones (
    id integer NOT NULL,
    usuario_id integer NOT NULL,
    alerta_id integer,
    mensaje text NOT NULL,
    canal public.canalnotificacion NOT NULL,
    leida boolean NOT NULL,
    fecha_envio timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: notificaciones_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.notificaciones_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: notificaciones_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.notificaciones_id_seq OWNED BY public.notificaciones.id;


--
-- Name: usuarios; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.usuarios (
    id integer NOT NULL,
    nombre character varying(100) NOT NULL,
    apellido character varying(100) NOT NULL,
    correo character varying(150) NOT NULL,
    usuario character varying(50) NOT NULL,
    password_hash character varying(255) NOT NULL,
    rol public.rolusuario NOT NULL,
    activo boolean NOT NULL,
    fecha_creacion timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: usuarios_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.usuarios_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: usuarios_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.usuarios_id_seq OWNED BY public.usuarios.id;


--
-- Name: alertas id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alertas ALTER COLUMN id SET DEFAULT nextval('public.alertas_id_seq'::regclass);


--
-- Name: auditoria id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auditoria ALTER COLUMN id SET DEFAULT nextval('public.auditoria_id_seq'::regclass);


--
-- Name: camaras id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.camaras ALTER COLUMN id SET DEFAULT nextval('public.camaras_id_seq'::regclass);


--
-- Name: evidencias id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evidencias ALTER COLUMN id SET DEFAULT nextval('public.evidencias_id_seq'::regclass);


--
-- Name: incidentes id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.incidentes ALTER COLUMN id SET DEFAULT nextval('public.incidentes_id_seq'::regclass);


--
-- Name: notificaciones id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notificaciones ALTER COLUMN id SET DEFAULT nextval('public.notificaciones_id_seq'::regclass);


--
-- Name: usuarios id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuarios ALTER COLUMN id SET DEFAULT nextval('public.usuarios_id_seq'::regclass);


--
-- Data for Name: alertas; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.alertas (id, incidente_id, mensaje, prioridad, estado, fecha_creacion, fecha_confirmacion, fecha_cierre, usuario_gestion_id) FROM stdin;
\.


--
-- Data for Name: auditoria; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.auditoria (id, usuario_id, accion, entidad, entidad_id, detalles, ip_origen, fecha_hora) FROM stdin;
1	1	LOGIN_FALLIDO	usuarios	1	Intento de acceso fallido: contraseña incorrecta para usuario 'admin'.	testclient	2026-11-18 11:53:13.189626-05
2	1	LOGIN_FALLIDO	usuarios	1	Intento de acceso fallido: contraseña incorrecta para usuario 'admin'.	127.0.0.1	2026-11-24 08:12:58.517248-05
3	1	LOGIN_FALLIDO	usuarios	1	Intento de acceso fallido: contraseña incorrecta para usuario 'admin'.	127.0.0.1	2026-11-24 08:13:14.876452-05
4	1	LOGIN_FALLIDO	usuarios	1	Intento de acceso fallido: contraseña incorrecta para usuario 'admin'.	127.0.0.1	2026-11-24 08:13:21.147193-05
5	1	RESET_PASSWORD_CLI	usuarios	1	Contraseña de administrador actualizada mediante script CLI seguro.	\N	2026-11-24 08:16:13.257659-05
6	1	LOGIN_EXITOSO	usuarios	1	Inicio de sesión exitoso para usuario 'admin' [Rol: ADMINISTRADOR].	127.0.0.1	2026-11-24 08:16:37.292595-05
7	1	LOGIN_EXITOSO	usuarios	1	Inicio de sesión exitoso para usuario 'admin' [Rol: ADMINISTRADOR].	127.0.0.1	2026-11-24 08:18:51.135906-05
8	1	CREAR_CAMARA	camaras	1	Cámara 'Cámara Pasillo Central' registrada en 'Pabellón A - Piso 1' (WEBCAM).	127.0.0.1	2026-11-24 08:26:56.135659-05
\.


--
-- Data for Name: camaras; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.camaras (id, nombre, ubicacion, rtsp_url, tipo_fuente, estado, activa, fps, resolucion, fecha_registro, fecha_actualizacion) FROM stdin;
1	Cámara Pasillo Central	Pabellón A - Piso 1	0	WEBCAM	DESCONECTADA	t	25	1280x720	2026-11-24 08:26:56.118819-05	\N
\.


--
-- Data for Name: evidencias; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.evidencias (id, incidente_id, tipo_archivo, ruta_archivo, tamano_bytes, hash_sha256, fecha_creacion) FROM stdin;
\.


--
-- Data for Name: incidentes; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.incidentes (id, camara_id, tipo, descripcion, nivel_riesgo, confianza, fecha_hora, estado, usuario_asignado_id, es_simulado) FROM stdin;
\.


--
-- Data for Name: notificaciones; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.notificaciones (id, usuario_id, alerta_id, mensaje, canal, leida, fecha_envio) FROM stdin;
\.


--
-- Data for Name: usuarios; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.usuarios (id, nombre, apellido, correo, usuario, password_hash, rol, activo, fecha_creacion) FROM stdin;
1	Administrador	Sistema	admin@violenciadetector.local	admin	$2b$12$YgpdIabbmEwBrgcAOl8B0ul5wPG4J53JGyKhLQuyBhM1zC8IgvAuu	ADMINISTRADOR	t	2026-11-18 11:46:13.962512-05
\.


--
-- Name: alertas_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.alertas_id_seq', 1, false);


--
-- Name: auditoria_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.auditoria_id_seq', 8, true);


--
-- Name: camaras_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.camaras_id_seq', 1, true);


--
-- Name: evidencias_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.evidencias_id_seq', 1, false);


--
-- Name: incidentes_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.incidentes_id_seq', 1, false);


--
-- Name: notificaciones_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.notificaciones_id_seq', 1, false);


--
-- Name: usuarios_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.usuarios_id_seq', 1, true);


--
-- Name: alertas alertas_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alertas
    ADD CONSTRAINT alertas_pkey PRIMARY KEY (id);


--
-- Name: auditoria auditoria_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auditoria
    ADD CONSTRAINT auditoria_pkey PRIMARY KEY (id);


--
-- Name: camaras camaras_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.camaras
    ADD CONSTRAINT camaras_pkey PRIMARY KEY (id);


--
-- Name: evidencias evidencias_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evidencias
    ADD CONSTRAINT evidencias_pkey PRIMARY KEY (id);


--
-- Name: incidentes incidentes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.incidentes
    ADD CONSTRAINT incidentes_pkey PRIMARY KEY (id);


--
-- Name: notificaciones notificaciones_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notificaciones
    ADD CONSTRAINT notificaciones_pkey PRIMARY KEY (id);


--
-- Name: usuarios usuarios_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuarios
    ADD CONSTRAINT usuarios_pkey PRIMARY KEY (id);


--
-- Name: ix_alertas_estado; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_alertas_estado ON public.alertas USING btree (estado);


--
-- Name: ix_alertas_fecha_creacion; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_alertas_fecha_creacion ON public.alertas USING btree (fecha_creacion);


--
-- Name: ix_alertas_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_alertas_id ON public.alertas USING btree (id);


--
-- Name: ix_alertas_incidente_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_alertas_incidente_id ON public.alertas USING btree (incidente_id);


--
-- Name: ix_auditoria_accion; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_auditoria_accion ON public.auditoria USING btree (accion);


--
-- Name: ix_auditoria_entidad; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_auditoria_entidad ON public.auditoria USING btree (entidad);


--
-- Name: ix_auditoria_fecha_hora; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_auditoria_fecha_hora ON public.auditoria USING btree (fecha_hora);


--
-- Name: ix_auditoria_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_auditoria_id ON public.auditoria USING btree (id);


--
-- Name: ix_auditoria_usuario_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_auditoria_usuario_id ON public.auditoria USING btree (usuario_id);


--
-- Name: ix_camaras_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_camaras_id ON public.camaras USING btree (id);


--
-- Name: ix_evidencias_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_evidencias_id ON public.evidencias USING btree (id);


--
-- Name: ix_evidencias_incidente_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_evidencias_incidente_id ON public.evidencias USING btree (incidente_id);


--
-- Name: ix_incidentes_camara_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_incidentes_camara_id ON public.incidentes USING btree (camara_id);


--
-- Name: ix_incidentes_estado; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_incidentes_estado ON public.incidentes USING btree (estado);


--
-- Name: ix_incidentes_fecha_hora; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_incidentes_fecha_hora ON public.incidentes USING btree (fecha_hora);


--
-- Name: ix_incidentes_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_incidentes_id ON public.incidentes USING btree (id);


--
-- Name: ix_incidentes_tipo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_incidentes_tipo ON public.incidentes USING btree (tipo);


--
-- Name: ix_incidentes_usuario_asignado_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_incidentes_usuario_asignado_id ON public.incidentes USING btree (usuario_asignado_id);


--
-- Name: ix_notificaciones_alerta_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_notificaciones_alerta_id ON public.notificaciones USING btree (alerta_id);


--
-- Name: ix_notificaciones_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_notificaciones_id ON public.notificaciones USING btree (id);


--
-- Name: ix_notificaciones_usuario_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_notificaciones_usuario_id ON public.notificaciones USING btree (usuario_id);


--
-- Name: ix_usuarios_correo; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ix_usuarios_correo ON public.usuarios USING btree (correo);


--
-- Name: ix_usuarios_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_usuarios_id ON public.usuarios USING btree (id);


--
-- Name: ix_usuarios_usuario; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ix_usuarios_usuario ON public.usuarios USING btree (usuario);


--
-- Name: alertas alertas_incidente_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alertas
    ADD CONSTRAINT alertas_incidente_id_fkey FOREIGN KEY (incidente_id) REFERENCES public.incidentes(id) ON DELETE CASCADE;


--
-- Name: alertas alertas_usuario_gestion_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alertas
    ADD CONSTRAINT alertas_usuario_gestion_id_fkey FOREIGN KEY (usuario_gestion_id) REFERENCES public.usuarios(id) ON DELETE SET NULL;


--
-- Name: auditoria auditoria_usuario_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auditoria
    ADD CONSTRAINT auditoria_usuario_id_fkey FOREIGN KEY (usuario_id) REFERENCES public.usuarios(id) ON DELETE SET NULL;


--
-- Name: evidencias evidencias_incidente_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evidencias
    ADD CONSTRAINT evidencias_incidente_id_fkey FOREIGN KEY (incidente_id) REFERENCES public.incidentes(id) ON DELETE CASCADE;


--
-- Name: incidentes incidentes_camara_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.incidentes
    ADD CONSTRAINT incidentes_camara_id_fkey FOREIGN KEY (camara_id) REFERENCES public.camaras(id) ON DELETE SET NULL;


--
-- Name: incidentes incidentes_usuario_asignado_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.incidentes
    ADD CONSTRAINT incidentes_usuario_asignado_id_fkey FOREIGN KEY (usuario_asignado_id) REFERENCES public.usuarios(id) ON DELETE SET NULL;


--
-- Name: notificaciones notificaciones_alerta_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notificaciones
    ADD CONSTRAINT notificaciones_alerta_id_fkey FOREIGN KEY (alerta_id) REFERENCES public.alertas(id) ON DELETE CASCADE;


--
-- Name: notificaciones notificaciones_usuario_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notificaciones
    ADD CONSTRAINT notificaciones_usuario_id_fkey FOREIGN KEY (usuario_id) REFERENCES public.usuarios(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict YBpdYiC1G38jStVgSDwqII32Zpx3hQ4xVIrzlQwZtg1EIuc4DMsFh5xg7FsBGdf

