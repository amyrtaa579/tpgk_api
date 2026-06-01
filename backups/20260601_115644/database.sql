--
-- PostgreSQL database dump
--

\restrict fDf79wzhPar5yVnaGdTp9ekGEVNhTPWZ6ROVpeXZOAnPdhPRkXI4sOiwGvfN9Zo

-- Dumped from database version 15.18
-- Dumped by pg_dump version 15.18

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: about_info; Type: TABLE; Schema: public; Owner: anmicius
--

CREATE TABLE public.about_info (
    id integer NOT NULL,
    title character varying(255) NOT NULL,
    description json NOT NULL,
    images json NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL
);


ALTER TABLE public.about_info OWNER TO anmicius;

--
-- Name: about_info_id_seq; Type: SEQUENCE; Schema: public; Owner: anmicius
--

CREATE SEQUENCE public.about_info_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.about_info_id_seq OWNER TO anmicius;

--
-- Name: about_info_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: anmicius
--

ALTER SEQUENCE public.about_info_id_seq OWNED BY public.about_info.id;


--
-- Name: admission_info; Type: TABLE; Schema: public; Owner: anmicius
--

CREATE TABLE public.admission_info (
    id integer NOT NULL,
    year integer NOT NULL,
    specialties_admission json NOT NULL,
    submission_methods json NOT NULL,
    important_dates json NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL
);


ALTER TABLE public.admission_info OWNER TO anmicius;

--
-- Name: admission_info_id_seq; Type: SEQUENCE; Schema: public; Owner: anmicius
--

CREATE SEQUENCE public.admission_info_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.admission_info_id_seq OWNER TO anmicius;

--
-- Name: admission_info_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: anmicius
--

ALTER SEQUENCE public.admission_info_id_seq OWNED BY public.admission_info.id;


--
-- Name: alembic_version; Type: TABLE; Schema: public; Owner: anmicius
--

CREATE TABLE public.alembic_version (
    version_num character varying(32) NOT NULL
);


ALTER TABLE public.alembic_version OWNER TO anmicius;

--
-- Name: document_files; Type: TABLE; Schema: public; Owner: anmicius
--

CREATE TABLE public.document_files (
    id integer NOT NULL,
    title character varying(255) NOT NULL,
    file_url character varying(500) NOT NULL,
    file_size integer,
    category character varying(100) NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL
);


ALTER TABLE public.document_files OWNER TO anmicius;

--
-- Name: document_files_id_seq; Type: SEQUENCE; Schema: public; Owner: anmicius
--

CREATE SEQUENCE public.document_files_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.document_files_id_seq OWNER TO anmicius;

--
-- Name: document_files_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: anmicius
--

ALTER SEQUENCE public.document_files_id_seq OWNED BY public.document_files.id;


--
-- Name: documents; Type: TABLE; Schema: public; Owner: anmicius
--

CREATE TABLE public.documents (
    id integer NOT NULL,
    title character varying(255) NOT NULL,
    category character varying(100) NOT NULL,
    file_url character varying(500) NOT NULL,
    file_size integer,
    images json NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL
);


ALTER TABLE public.documents OWNER TO anmicius;

--
-- Name: documents_id_seq; Type: SEQUENCE; Schema: public; Owner: anmicius
--

CREATE SEQUENCE public.documents_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.documents_id_seq OWNER TO anmicius;

--
-- Name: documents_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: anmicius
--

ALTER SEQUENCE public.documents_id_seq OWNED BY public.documents.id;


--
-- Name: faq; Type: TABLE; Schema: public; Owner: anmicius
--

CREATE TABLE public.faq (
    id integer NOT NULL,
    question text NOT NULL,
    answer json NOT NULL,
    category character varying(100) NOT NULL,
    show_in_admission boolean NOT NULL,
    images json NOT NULL,
    documents json NOT NULL,
    document_file_ids json NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL
);


ALTER TABLE public.faq OWNER TO anmicius;

--
-- Name: faq_id_seq; Type: SEQUENCE; Schema: public; Owner: anmicius
--

CREATE SEQUENCE public.faq_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.faq_id_seq OWNER TO anmicius;

--
-- Name: faq_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: anmicius
--

ALTER SEQUENCE public.faq_id_seq OWNED BY public.faq.id;


--
-- Name: gallery_images; Type: TABLE; Schema: public; Owner: anmicius
--

CREATE TABLE public.gallery_images (
    id integer NOT NULL,
    url character varying(500) NOT NULL,
    thumbnail character varying(500) NOT NULL,
    alt character varying(255) NOT NULL,
    category character varying(100) NOT NULL,
    caption character varying(255),
    date_taken timestamp without time zone,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL
);


ALTER TABLE public.gallery_images OWNER TO anmicius;

--
-- Name: gallery_images_id_seq; Type: SEQUENCE; Schema: public; Owner: anmicius
--

CREATE SEQUENCE public.gallery_images_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.gallery_images_id_seq OWNER TO anmicius;

--
-- Name: gallery_images_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: anmicius
--

ALTER SEQUENCE public.gallery_images_id_seq OWNED BY public.gallery_images.id;


--
-- Name: interesting_facts; Type: TABLE; Schema: public; Owner: anmicius
--

CREATE TABLE public.interesting_facts (
    id integer NOT NULL,
    specialty_code character varying(20) NOT NULL,
    title character varying(255) NOT NULL,
    description json NOT NULL,
    images json NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL
);


ALTER TABLE public.interesting_facts OWNER TO anmicius;

--
-- Name: interesting_facts_id_seq; Type: SEQUENCE; Schema: public; Owner: anmicius
--

CREATE SEQUENCE public.interesting_facts_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.interesting_facts_id_seq OWNER TO anmicius;

--
-- Name: interesting_facts_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: anmicius
--

ALTER SEQUENCE public.interesting_facts_id_seq OWNED BY public.interesting_facts.id;


--
-- Name: news; Type: TABLE; Schema: public; Owner: anmicius
--

CREATE TABLE public.news (
    id integer NOT NULL,
    title character varying(255) NOT NULL,
    slug character varying(255) NOT NULL,
    preview_text text NOT NULL,
    content json NOT NULL,
    preview_image character varying(500),
    gallery json NOT NULL,
    published_at timestamp without time zone NOT NULL,
    views integer NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL
);


ALTER TABLE public.news OWNER TO anmicius;

--
-- Name: news_id_seq; Type: SEQUENCE; Schema: public; Owner: anmicius
--

CREATE SEQUENCE public.news_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.news_id_seq OWNER TO anmicius;

--
-- Name: news_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: anmicius
--

ALTER SEQUENCE public.news_id_seq OWNED BY public.news.id;


--
-- Name: refresh_tokens; Type: TABLE; Schema: public; Owner: anmicius
--

CREATE TABLE public.refresh_tokens (
    id integer NOT NULL,
    user_id integer NOT NULL,
    token character varying(500) NOT NULL,
    expires_at timestamp without time zone NOT NULL,
    created_at timestamp without time zone NOT NULL
);


ALTER TABLE public.refresh_tokens OWNER TO anmicius;

--
-- Name: refresh_tokens_id_seq; Type: SEQUENCE; Schema: public; Owner: anmicius
--

CREATE SEQUENCE public.refresh_tokens_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.refresh_tokens_id_seq OWNER TO anmicius;

--
-- Name: refresh_tokens_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: anmicius
--

ALTER SEQUENCE public.refresh_tokens_id_seq OWNED BY public.refresh_tokens.id;


--
-- Name: specialties; Type: TABLE; Schema: public; Owner: anmicius
--

CREATE TABLE public.specialties (
    id integer NOT NULL,
    code character varying(20) NOT NULL,
    name character varying(255) NOT NULL,
    short_description text NOT NULL,
    description json NOT NULL,
    exams json NOT NULL,
    images json NOT NULL,
    documents json NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL
);


ALTER TABLE public.specialties OWNER TO anmicius;

--
-- Name: specialties_id_seq; Type: SEQUENCE; Schema: public; Owner: anmicius
--

CREATE SEQUENCE public.specialties_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.specialties_id_seq OWNER TO anmicius;

--
-- Name: specialties_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: anmicius
--

ALTER SEQUENCE public.specialties_id_seq OWNED BY public.specialties.id;


--
-- Name: specialty_education_options; Type: TABLE; Schema: public; Owner: anmicius
--

CREATE TABLE public.specialty_education_options (
    id integer NOT NULL,
    specialty_id integer NOT NULL,
    education_level character varying(100) NOT NULL,
    duration character varying(50) NOT NULL,
    budget_places integer NOT NULL,
    paid_places integer NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL
);


ALTER TABLE public.specialty_education_options OWNER TO anmicius;

--
-- Name: specialty_education_options_id_seq; Type: SEQUENCE; Schema: public; Owner: anmicius
--

CREATE SEQUENCE public.specialty_education_options_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.specialty_education_options_id_seq OWNER TO anmicius;

--
-- Name: specialty_education_options_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: anmicius
--

ALTER SEQUENCE public.specialty_education_options_id_seq OWNED BY public.specialty_education_options.id;


--
-- Name: test_questions; Type: TABLE; Schema: public; Owner: anmicius
--

CREATE TABLE public.test_questions (
    id integer NOT NULL,
    text text NOT NULL,
    options json NOT NULL,
    answer_scores json NOT NULL,
    image_url character varying(500),
    documents json NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL
);


ALTER TABLE public.test_questions OWNER TO anmicius;

--
-- Name: test_questions_id_seq; Type: SEQUENCE; Schema: public; Owner: anmicius
--

CREATE SEQUENCE public.test_questions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.test_questions_id_seq OWNER TO anmicius;

--
-- Name: test_questions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: anmicius
--

ALTER SEQUENCE public.test_questions_id_seq OWNED BY public.test_questions.id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: anmicius
--

CREATE TABLE public.users (
    id integer NOT NULL,
    email character varying(255) NOT NULL,
    username character varying(100) NOT NULL,
    hashed_password character varying(255) NOT NULL,
    is_active boolean NOT NULL,
    is_superuser boolean NOT NULL,
    created_at timestamp without time zone NOT NULL,
    updated_at timestamp without time zone NOT NULL
);


ALTER TABLE public.users OWNER TO anmicius;

--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: anmicius
--

CREATE SEQUENCE public.users_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.users_id_seq OWNER TO anmicius;

--
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: anmicius
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- Name: about_info id; Type: DEFAULT; Schema: public; Owner: anmicius
--

ALTER TABLE ONLY public.about_info ALTER COLUMN id SET DEFAULT nextval('public.about_info_id_seq'::regclass);


--
-- Name: admission_info id; Type: DEFAULT; Schema: public; Owner: anmicius
--

ALTER TABLE ONLY public.admission_info ALTER COLUMN id SET DEFAULT nextval('public.admission_info_id_seq'::regclass);


--
-- Name: document_files id; Type: DEFAULT; Schema: public; Owner: anmicius
--

ALTER TABLE ONLY public.document_files ALTER COLUMN id SET DEFAULT nextval('public.document_files_id_seq'::regclass);


--
-- Name: documents id; Type: DEFAULT; Schema: public; Owner: anmicius
--

ALTER TABLE ONLY public.documents ALTER COLUMN id SET DEFAULT nextval('public.documents_id_seq'::regclass);


--
-- Name: faq id; Type: DEFAULT; Schema: public; Owner: anmicius
--

ALTER TABLE ONLY public.faq ALTER COLUMN id SET DEFAULT nextval('public.faq_id_seq'::regclass);


--
-- Name: gallery_images id; Type: DEFAULT; Schema: public; Owner: anmicius
--

ALTER TABLE ONLY public.gallery_images ALTER COLUMN id SET DEFAULT nextval('public.gallery_images_id_seq'::regclass);


--
-- Name: interesting_facts id; Type: DEFAULT; Schema: public; Owner: anmicius
--

ALTER TABLE ONLY public.interesting_facts ALTER COLUMN id SET DEFAULT nextval('public.interesting_facts_id_seq'::regclass);


--
-- Name: news id; Type: DEFAULT; Schema: public; Owner: anmicius
--

ALTER TABLE ONLY public.news ALTER COLUMN id SET DEFAULT nextval('public.news_id_seq'::regclass);


--
-- Name: refresh_tokens id; Type: DEFAULT; Schema: public; Owner: anmicius
--

ALTER TABLE ONLY public.refresh_tokens ALTER COLUMN id SET DEFAULT nextval('public.refresh_tokens_id_seq'::regclass);


--
-- Name: specialties id; Type: DEFAULT; Schema: public; Owner: anmicius
--

ALTER TABLE ONLY public.specialties ALTER COLUMN id SET DEFAULT nextval('public.specialties_id_seq'::regclass);


--
-- Name: specialty_education_options id; Type: DEFAULT; Schema: public; Owner: anmicius
--

ALTER TABLE ONLY public.specialty_education_options ALTER COLUMN id SET DEFAULT nextval('public.specialty_education_options_id_seq'::regclass);


--
-- Name: test_questions id; Type: DEFAULT; Schema: public; Owner: anmicius
--

ALTER TABLE ONLY public.test_questions ALTER COLUMN id SET DEFAULT nextval('public.test_questions_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: anmicius
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Data for Name: about_info; Type: TABLE DATA; Schema: public; Owner: anmicius
--

COPY public.about_info (id, title, description, images, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: admission_info; Type: TABLE DATA; Schema: public; Owner: anmicius
--

COPY public.admission_info (id, year, specialties_admission, submission_methods, important_dates, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: alembic_version; Type: TABLE DATA; Schema: public; Owner: anmicius
--

COPY public.alembic_version (version_num) FROM stdin;
9d22934fa357
\.


--
-- Data for Name: document_files; Type: TABLE DATA; Schema: public; Owner: anmicius
--

COPY public.document_files (id, title, file_url, file_size, category, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: documents; Type: TABLE DATA; Schema: public; Owner: anmicius
--

COPY public.documents (id, title, category, file_url, file_size, images, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: faq; Type: TABLE DATA; Schema: public; Owner: anmicius
--

COPY public.faq (id, question, answer, category, show_in_admission, images, documents, document_file_ids, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: gallery_images; Type: TABLE DATA; Schema: public; Owner: anmicius
--

COPY public.gallery_images (id, url, thumbnail, alt, category, caption, date_taken, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: interesting_facts; Type: TABLE DATA; Schema: public; Owner: anmicius
--

COPY public.interesting_facts (id, specialty_code, title, description, images, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: news; Type: TABLE DATA; Schema: public; Owner: anmicius
--

COPY public.news (id, title, slug, preview_text, content, preview_image, gallery, published_at, views, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: refresh_tokens; Type: TABLE DATA; Schema: public; Owner: anmicius
--

COPY public.refresh_tokens (id, user_id, token, expires_at, created_at) FROM stdin;
\.


--
-- Data for Name: specialties; Type: TABLE DATA; Schema: public; Owner: anmicius
--

COPY public.specialties (id, code, name, short_description, description, exams, images, documents, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: specialty_education_options; Type: TABLE DATA; Schema: public; Owner: anmicius
--

COPY public.specialty_education_options (id, specialty_id, education_level, duration, budget_places, paid_places, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: test_questions; Type: TABLE DATA; Schema: public; Owner: anmicius
--

COPY public.test_questions (id, text, options, answer_scores, image_url, documents, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: anmicius
--

COPY public.users (id, email, username, hashed_password, is_active, is_superuser, created_at, updated_at) FROM stdin;
1	luxidianlux@gmail.com	admin	$2b$12$WNs912QzdWxPPpR2163ySO0t6XVCwLgjKVO4dh/5.cjLpzNR8cPre	t	t	2026-06-01 11:40:13.898192	2026-06-01 11:40:13.898196
\.


--
-- Name: about_info_id_seq; Type: SEQUENCE SET; Schema: public; Owner: anmicius
--

SELECT pg_catalog.setval('public.about_info_id_seq', 1, false);


--
-- Name: admission_info_id_seq; Type: SEQUENCE SET; Schema: public; Owner: anmicius
--

SELECT pg_catalog.setval('public.admission_info_id_seq', 1, false);


--
-- Name: document_files_id_seq; Type: SEQUENCE SET; Schema: public; Owner: anmicius
--

SELECT pg_catalog.setval('public.document_files_id_seq', 1, false);


--
-- Name: documents_id_seq; Type: SEQUENCE SET; Schema: public; Owner: anmicius
--

SELECT pg_catalog.setval('public.documents_id_seq', 1, false);


--
-- Name: faq_id_seq; Type: SEQUENCE SET; Schema: public; Owner: anmicius
--

SELECT pg_catalog.setval('public.faq_id_seq', 1, false);


--
-- Name: gallery_images_id_seq; Type: SEQUENCE SET; Schema: public; Owner: anmicius
--

SELECT pg_catalog.setval('public.gallery_images_id_seq', 1, false);


--
-- Name: interesting_facts_id_seq; Type: SEQUENCE SET; Schema: public; Owner: anmicius
--

SELECT pg_catalog.setval('public.interesting_facts_id_seq', 1, false);


--
-- Name: news_id_seq; Type: SEQUENCE SET; Schema: public; Owner: anmicius
--

SELECT pg_catalog.setval('public.news_id_seq', 1, false);


--
-- Name: refresh_tokens_id_seq; Type: SEQUENCE SET; Schema: public; Owner: anmicius
--

SELECT pg_catalog.setval('public.refresh_tokens_id_seq', 1, false);


--
-- Name: specialties_id_seq; Type: SEQUENCE SET; Schema: public; Owner: anmicius
--

SELECT pg_catalog.setval('public.specialties_id_seq', 1, false);


--
-- Name: specialty_education_options_id_seq; Type: SEQUENCE SET; Schema: public; Owner: anmicius
--

SELECT pg_catalog.setval('public.specialty_education_options_id_seq', 1, false);


--
-- Name: test_questions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: anmicius
--

SELECT pg_catalog.setval('public.test_questions_id_seq', 1, false);


--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: anmicius
--

SELECT pg_catalog.setval('public.users_id_seq', 1, true);


--
-- Name: about_info about_info_pkey; Type: CONSTRAINT; Schema: public; Owner: anmicius
--

ALTER TABLE ONLY public.about_info
    ADD CONSTRAINT about_info_pkey PRIMARY KEY (id);


--
-- Name: admission_info admission_info_pkey; Type: CONSTRAINT; Schema: public; Owner: anmicius
--

ALTER TABLE ONLY public.admission_info
    ADD CONSTRAINT admission_info_pkey PRIMARY KEY (id);


--
-- Name: alembic_version alembic_version_pkc; Type: CONSTRAINT; Schema: public; Owner: anmicius
--

ALTER TABLE ONLY public.alembic_version
    ADD CONSTRAINT alembic_version_pkc PRIMARY KEY (version_num);


--
-- Name: document_files document_files_pkey; Type: CONSTRAINT; Schema: public; Owner: anmicius
--

ALTER TABLE ONLY public.document_files
    ADD CONSTRAINT document_files_pkey PRIMARY KEY (id);


--
-- Name: documents documents_pkey; Type: CONSTRAINT; Schema: public; Owner: anmicius
--

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT documents_pkey PRIMARY KEY (id);


--
-- Name: faq faq_pkey; Type: CONSTRAINT; Schema: public; Owner: anmicius
--

ALTER TABLE ONLY public.faq
    ADD CONSTRAINT faq_pkey PRIMARY KEY (id);


--
-- Name: gallery_images gallery_images_pkey; Type: CONSTRAINT; Schema: public; Owner: anmicius
--

ALTER TABLE ONLY public.gallery_images
    ADD CONSTRAINT gallery_images_pkey PRIMARY KEY (id);


--
-- Name: interesting_facts interesting_facts_pkey; Type: CONSTRAINT; Schema: public; Owner: anmicius
--

ALTER TABLE ONLY public.interesting_facts
    ADD CONSTRAINT interesting_facts_pkey PRIMARY KEY (id);


--
-- Name: news news_pkey; Type: CONSTRAINT; Schema: public; Owner: anmicius
--

ALTER TABLE ONLY public.news
    ADD CONSTRAINT news_pkey PRIMARY KEY (id);


--
-- Name: refresh_tokens refresh_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: anmicius
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_pkey PRIMARY KEY (id);


--
-- Name: specialties specialties_pkey; Type: CONSTRAINT; Schema: public; Owner: anmicius
--

ALTER TABLE ONLY public.specialties
    ADD CONSTRAINT specialties_pkey PRIMARY KEY (id);


--
-- Name: specialty_education_options specialty_education_options_pkey; Type: CONSTRAINT; Schema: public; Owner: anmicius
--

ALTER TABLE ONLY public.specialty_education_options
    ADD CONSTRAINT specialty_education_options_pkey PRIMARY KEY (id);


--
-- Name: test_questions test_questions_pkey; Type: CONSTRAINT; Schema: public; Owner: anmicius
--

ALTER TABLE ONLY public.test_questions
    ADD CONSTRAINT test_questions_pkey PRIMARY KEY (id);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: anmicius
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: ix_admission_info_year; Type: INDEX; Schema: public; Owner: anmicius
--

CREATE UNIQUE INDEX ix_admission_info_year ON public.admission_info USING btree (year);


--
-- Name: ix_document_files_category; Type: INDEX; Schema: public; Owner: anmicius
--

CREATE INDEX ix_document_files_category ON public.document_files USING btree (category);


--
-- Name: ix_documents_category; Type: INDEX; Schema: public; Owner: anmicius
--

CREATE INDEX ix_documents_category ON public.documents USING btree (category);


--
-- Name: ix_faq_category; Type: INDEX; Schema: public; Owner: anmicius
--

CREATE INDEX ix_faq_category ON public.faq USING btree (category);


--
-- Name: ix_gallery_images_category; Type: INDEX; Schema: public; Owner: anmicius
--

CREATE INDEX ix_gallery_images_category ON public.gallery_images USING btree (category);


--
-- Name: ix_interesting_facts_specialty_code; Type: INDEX; Schema: public; Owner: anmicius
--

CREATE INDEX ix_interesting_facts_specialty_code ON public.interesting_facts USING btree (specialty_code);


--
-- Name: ix_news_published_at; Type: INDEX; Schema: public; Owner: anmicius
--

CREATE INDEX ix_news_published_at ON public.news USING btree (published_at);


--
-- Name: ix_news_slug; Type: INDEX; Schema: public; Owner: anmicius
--

CREATE UNIQUE INDEX ix_news_slug ON public.news USING btree (slug);


--
-- Name: ix_refresh_tokens_token; Type: INDEX; Schema: public; Owner: anmicius
--

CREATE UNIQUE INDEX ix_refresh_tokens_token ON public.refresh_tokens USING btree (token);


--
-- Name: ix_refresh_tokens_user_id; Type: INDEX; Schema: public; Owner: anmicius
--

CREATE INDEX ix_refresh_tokens_user_id ON public.refresh_tokens USING btree (user_id);


--
-- Name: ix_specialties_code; Type: INDEX; Schema: public; Owner: anmicius
--

CREATE UNIQUE INDEX ix_specialties_code ON public.specialties USING btree (code);


--
-- Name: ix_specialty_education_options_specialty_id; Type: INDEX; Schema: public; Owner: anmicius
--

CREATE INDEX ix_specialty_education_options_specialty_id ON public.specialty_education_options USING btree (specialty_id);


--
-- Name: ix_users_email; Type: INDEX; Schema: public; Owner: anmicius
--

CREATE UNIQUE INDEX ix_users_email ON public.users USING btree (email);


--
-- Name: ix_users_username; Type: INDEX; Schema: public; Owner: anmicius
--

CREATE UNIQUE INDEX ix_users_username ON public.users USING btree (username);


--
-- Name: interesting_facts interesting_facts_specialty_code_fkey; Type: FK CONSTRAINT; Schema: public; Owner: anmicius
--

ALTER TABLE ONLY public.interesting_facts
    ADD CONSTRAINT interesting_facts_specialty_code_fkey FOREIGN KEY (specialty_code) REFERENCES public.specialties(code) ON DELETE CASCADE;


--
-- Name: refresh_tokens refresh_tokens_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: anmicius
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: specialty_education_options specialty_education_options_specialty_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: anmicius
--

ALTER TABLE ONLY public.specialty_education_options
    ADD CONSTRAINT specialty_education_options_specialty_id_fkey FOREIGN KEY (specialty_id) REFERENCES public.specialties(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict fDf79wzhPar5yVnaGdTp9ekGEVNhTPWZ6ROVpeXZOAnPdhPRkXI4sOiwGvfN9Zo

