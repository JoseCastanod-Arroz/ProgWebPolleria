--
-- PostgreSQL database dump
--

\restrict zuc3rbChfrrwPP18vmFdyxwf65VEe7jUJly2YviCNMp6RpxcXWeVdXeCBhlf4sV

-- Dumped from database version 17.10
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
-- Name: fn_asignar_precio_pedido(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_asignar_precio_pedido() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    SELECT precio INTO NEW.precio 
    FROM plato 
    WHERE id = NEW.id_plato;

    RETURN NEW;
END;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: agente_servicio; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.agente_servicio (
    cc character varying(13) NOT NULL,
    nombre character varying(100),
    telefono character varying(20),
    direccion character varying(200),
    salario numeric(10,2),
    id_rol integer
);


--
-- Name: cliente; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cliente (
    cc character varying(13) NOT NULL,
    nombre character varying(100),
    telefono character varying(20),
    direccion character varying(200)
);


--
-- Name: cocinero; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cocinero (
    cc character varying(13) NOT NULL,
    nombre character varying(100),
    telefono character varying(20),
    direccion character varying(200),
    salario numeric(10,2)
);


--
-- Name: compra_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.compra_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: compra; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.compra (
    id integer DEFAULT nextval('public.compra_id_seq'::regclass) NOT NULL,
    descripcion character varying(500),
    id_metodo_pago integer,
    id_proveedor character varying(15)
);


--
-- Name: ingrediente; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ingrediente (
    id integer NOT NULL,
    nombre character varying(100),
    descripcion character varying(500),
    unidad_medida character varying(50)
);


--
-- Name: mesa; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.mesa (
    id integer NOT NULL,
    nro_sillas integer
);


--
-- Name: metodo_pago; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.metodo_pago (
    id integer NOT NULL,
    metodo character varying(50)
);


--
-- Name: movimiento_inventario_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.movimiento_inventario_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: movimiento_inventario; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.movimiento_inventario (
    id integer DEFAULT nextval('public.movimiento_inventario_id_seq'::regclass) NOT NULL,
    fecha date,
    cantidad numeric(10,2),
    precio_unitario numeric(10,2),
    id_tipo_movimiento integer,
    id_ingrediente integer,
    id_compra integer
);


--
-- Name: pedido_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.pedido_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: pedido; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pedido (
    id integer DEFAULT nextval('public.pedido_id_seq'::regclass) NOT NULL,
    novedad character varying(500),
    precio numeric(10,2),
    id_proceso integer,
    id_cocinero character varying(13),
    id_servicio integer,
    id_plato integer
);


--
-- Name: plato; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.plato (
    id integer NOT NULL,
    nombre character varying(100),
    precio numeric(10,2),
    descripcion character varying(500)
);


--
-- Name: proceso; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.proceso (
    id integer NOT NULL,
    descripcion character varying(100)
);


--
-- Name: proveedor; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.proveedor (
    nit character varying(15) NOT NULL,
    nombre character varying(120),
    direccion character varying(200),
    telefono character varying(20)
);


--
-- Name: receta; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.receta (
    id integer NOT NULL,
    unidad_medida character varying(50),
    cantidad numeric(10,2),
    id_plato integer,
    id_ingrediente integer
);


--
-- Name: rol; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rol (
    id integer NOT NULL,
    nombre character varying(50)
);


--
-- Name: servicio_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.servicio_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: servicio; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.servicio (
    id integer DEFAULT nextval('public.servicio_id_seq'::regclass) NOT NULL,
    hora_ingreso timestamp without time zone,
    hora_salida timestamp without time zone,
    id_mesa integer,
    id_agenteservicio character varying(13),
    id_tipo_servicio integer,
    id_cliente character varying(13)
);


--
-- Name: tipo_movimiento; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tipo_movimiento (
    id integer NOT NULL,
    descripcion character varying(100)
);


--
-- Name: tipo_servicio; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tipo_servicio (
    id integer NOT NULL,
    tipo character varying(100)
);


--
-- Name: v_detalle_pedidos_servicio; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_detalle_pedidos_servicio AS
 SELECT p.id_servicio,
    p.id AS id_pedido,
    pl.nombre AS nombre_plato,
    pl.precio AS precio_plato,
    p.novedad,
    c.nombre AS nombre_cocinero
   FROM ((public.pedido p
     JOIN public.plato pl ON ((p.id_plato = pl.id)))
     LEFT JOIN public.cocinero c ON (((p.id_cocinero)::text = (c.cc)::text)));


--
-- Name: v_monitoreo_cocina; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_monitoreo_cocina AS
 SELECT p.id AS id_pedido,
    s.id_mesa,
    pl.nombre AS nombre_plato,
    p.novedad,
    pr.descripcion AS estado_proceso,
    p.id_proceso,
    s.hora_ingreso
   FROM (((public.pedido p
     JOIN public.servicio s ON ((p.id_servicio = s.id)))
     JOIN public.plato pl ON ((p.id_plato = pl.id)))
     JOIN public.proceso pr ON ((p.id_proceso = pr.id)))
  WHERE (s.hora_salida IS NULL);


--
-- Name: vista_empleados; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_empleados AS
 SELECT a.cc,
    a.nombre,
    a.telefono,
    a.direccion,
    a.salario,
    r.id AS rol
   FROM (public.agente_servicio a
     JOIN public.rol r ON ((a.id_rol = r.id)))
UNION
 SELECT c.cc,
    c.nombre,
    c.telefono,
    c.direccion,
    c.salario,
    3 AS rol
   FROM public.cocinero c;


--
-- Name: vista_empleados2; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.vista_empleados2 AS
 SELECT a.cc,
    a.nombre,
    a.telefono,
    a.direccion,
    a.salario,
    a.id_rol AS rol
   FROM public.agente_servicio a
UNION
 SELECT c.cc,
    c.nombre,
    c.telefono,
    c.direccion,
    c.salario,
    3 AS rol
   FROM public.cocinero c;


--
-- Name: agente_servicio agente_servicio_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.agente_servicio
    ADD CONSTRAINT agente_servicio_pkey PRIMARY KEY (cc);


--
-- Name: cliente cliente_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cliente
    ADD CONSTRAINT cliente_pkey PRIMARY KEY (cc);


--
-- Name: cocinero cocinero_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cocinero
    ADD CONSTRAINT cocinero_pkey PRIMARY KEY (cc);


--
-- Name: compra compra_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.compra
    ADD CONSTRAINT compra_pkey PRIMARY KEY (id);


--
-- Name: ingrediente ingrediente_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ingrediente
    ADD CONSTRAINT ingrediente_pkey PRIMARY KEY (id);


--
-- Name: mesa mesa_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mesa
    ADD CONSTRAINT mesa_pkey PRIMARY KEY (id);


--
-- Name: metodo_pago metodo_pago_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.metodo_pago
    ADD CONSTRAINT metodo_pago_pkey PRIMARY KEY (id);


--
-- Name: movimiento_inventario movimiento_inventario_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movimiento_inventario
    ADD CONSTRAINT movimiento_inventario_pkey PRIMARY KEY (id);


--
-- Name: pedido pedido_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pedido
    ADD CONSTRAINT pedido_pkey PRIMARY KEY (id);


--
-- Name: plato plato_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plato
    ADD CONSTRAINT plato_pkey PRIMARY KEY (id);


--
-- Name: proceso proceso_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.proceso
    ADD CONSTRAINT proceso_pkey PRIMARY KEY (id);


--
-- Name: proveedor proveedor_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.proveedor
    ADD CONSTRAINT proveedor_pkey PRIMARY KEY (nit);


--
-- Name: receta receta_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.receta
    ADD CONSTRAINT receta_pkey PRIMARY KEY (id);


--
-- Name: rol rol_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rol
    ADD CONSTRAINT rol_pkey PRIMARY KEY (id);


--
-- Name: servicio servicio_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.servicio
    ADD CONSTRAINT servicio_pkey PRIMARY KEY (id);


--
-- Name: tipo_movimiento tipo_movimiento_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tipo_movimiento
    ADD CONSTRAINT tipo_movimiento_pkey PRIMARY KEY (id);


--
-- Name: tipo_servicio tipo_servicio_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tipo_servicio
    ADD CONSTRAINT tipo_servicio_pkey PRIMARY KEY (id);


--
-- Name: pedido tr_antes_insertar_pedido; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER tr_antes_insertar_pedido BEFORE INSERT ON public.pedido FOR EACH ROW EXECUTE FUNCTION public.fn_asignar_precio_pedido();


--
-- Name: agente_servicio agente_servicio_id_rol_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.agente_servicio
    ADD CONSTRAINT agente_servicio_id_rol_fkey FOREIGN KEY (id_rol) REFERENCES public.rol(id);


--
-- Name: compra compra_id_metodo_pago_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.compra
    ADD CONSTRAINT compra_id_metodo_pago_fkey FOREIGN KEY (id_metodo_pago) REFERENCES public.metodo_pago(id);


--
-- Name: compra compra_id_proveedor_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.compra
    ADD CONSTRAINT compra_id_proveedor_fkey FOREIGN KEY (id_proveedor) REFERENCES public.proveedor(nit);


--
-- Name: movimiento_inventario movimiento_inventario_id_compra_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movimiento_inventario
    ADD CONSTRAINT movimiento_inventario_id_compra_fkey FOREIGN KEY (id_compra) REFERENCES public.compra(id) ON DELETE CASCADE;


--
-- Name: movimiento_inventario movimiento_inventario_id_ingrediente_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movimiento_inventario
    ADD CONSTRAINT movimiento_inventario_id_ingrediente_fkey FOREIGN KEY (id_ingrediente) REFERENCES public.ingrediente(id);


--
-- Name: movimiento_inventario movimiento_inventario_id_tipo_movimiento_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movimiento_inventario
    ADD CONSTRAINT movimiento_inventario_id_tipo_movimiento_fkey FOREIGN KEY (id_tipo_movimiento) REFERENCES public.tipo_movimiento(id);


--
-- Name: pedido pedido_id_cocinero_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pedido
    ADD CONSTRAINT pedido_id_cocinero_fkey FOREIGN KEY (id_cocinero) REFERENCES public.cocinero(cc);


--
-- Name: pedido pedido_id_plato_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pedido
    ADD CONSTRAINT pedido_id_plato_fkey FOREIGN KEY (id_plato) REFERENCES public.plato(id);


--
-- Name: pedido pedido_id_proceso_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pedido
    ADD CONSTRAINT pedido_id_proceso_fkey FOREIGN KEY (id_proceso) REFERENCES public.proceso(id);


--
-- Name: receta receta_id_ingrediente_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.receta
    ADD CONSTRAINT receta_id_ingrediente_fkey FOREIGN KEY (id_ingrediente) REFERENCES public.ingrediente(id);


--
-- Name: receta receta_id_plato_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.receta
    ADD CONSTRAINT receta_id_plato_fkey FOREIGN KEY (id_plato) REFERENCES public.plato(id);


--
-- Name: servicio servicio_id_agenteservicio_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.servicio
    ADD CONSTRAINT servicio_id_agenteservicio_fkey FOREIGN KEY (id_agenteservicio) REFERENCES public.agente_servicio(cc);


--
-- Name: servicio servicio_id_cliente_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.servicio
    ADD CONSTRAINT servicio_id_cliente_fkey FOREIGN KEY (id_cliente) REFERENCES public.cliente(cc);


--
-- Name: servicio servicio_id_mesa_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.servicio
    ADD CONSTRAINT servicio_id_mesa_fkey FOREIGN KEY (id_mesa) REFERENCES public.mesa(id);


--
-- Name: servicio servicio_id_tipo_servicio_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.servicio
    ADD CONSTRAINT servicio_id_tipo_servicio_fkey FOREIGN KEY (id_tipo_servicio) REFERENCES public.tipo_servicio(id);


--
-- PostgreSQL database dump complete
--

\unrestrict zuc3rbChfrrwPP18vmFdyxwf65VEe7jUJly2YviCNMp6RpxcXWeVdXeCBhlf4sV

