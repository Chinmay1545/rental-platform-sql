--
-- PostgreSQL database dump
--

\restrict OzPm1ZklODcGqyHYdjHdYQVmiSLwzS03wGzSIUtXwCbeOJWhdPHkUsqCWMRCbMA

-- Dumped from database version 18.6 (Homebrew)
-- Dumped by pg_dump version 18.6 (Homebrew)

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

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: landlord; Type: TABLE; Schema: public; Owner: akall
--

CREATE TABLE public.landlord (
    person_id integer NOT NULL,
    company_name character varying(100)
);


ALTER TABLE public.landlord OWNER TO akall;

--
-- Name: lease; Type: TABLE; Schema: public; Owner: akall
--

CREATE TABLE public.lease (
    lease_id integer NOT NULL,
    property_id integer NOT NULL,
    unit_no character varying(10) NOT NULL,
    start_date date NOT NULL,
    end_date date NOT NULL,
    monthly_rent numeric(8,2) NOT NULL,
    deposit numeric(8,2) NOT NULL,
    status character varying(15) NOT NULL,
    CONSTRAINT lease_check CHECK ((end_date > start_date)),
    CONSTRAINT lease_deposit_check CHECK ((deposit > (0)::numeric)),
    CONSTRAINT lease_monthly_rent_check CHECK ((monthly_rent > (0)::numeric)),
    CONSTRAINT lease_status_check CHECK (((status)::text = ANY ((ARRAY['pending'::character varying, 'active'::character varying, 'ended'::character varying])::text[])))
);


ALTER TABLE public.lease OWNER TO akall;

--
-- Name: maintenance_request; Type: TABLE; Schema: public; Owner: akall
--

CREATE TABLE public.maintenance_request (
    request_id integer NOT NULL,
    tenant_id integer NOT NULL,
    property_id integer NOT NULL,
    unit_no character varying(10) NOT NULL,
    description character varying(200) NOT NULL,
    status character varying(15) NOT NULL,
    submitted_date date NOT NULL,
    resolved_date date,
    cost numeric(8,2),
    ai_category character varying(20),
    ai_urgency character varying(10),
    CONSTRAINT maintenance_request_ai_urgency_check CHECK (((ai_urgency)::text = ANY ((ARRAY['low'::character varying, 'medium'::character varying, 'high'::character varying, 'emergency'::character varying])::text[]))),
    CONSTRAINT maintenance_request_check CHECK (((resolved_date IS NULL) OR (resolved_date >= submitted_date))),
    CONSTRAINT maintenance_request_cost_check CHECK ((cost > (0)::numeric)),
    CONSTRAINT maintenance_request_status_check CHECK (((status)::text = ANY ((ARRAY['open'::character varying, 'in_progress'::character varying, 'resolved'::character varying])::text[])))
);


ALTER TABLE public.maintenance_request OWNER TO akall;

--
-- Name: person; Type: TABLE; Schema: public; Owner: akall
--

CREATE TABLE public.person (
    person_id integer NOT NULL,
    name character varying(100) NOT NULL,
    email character varying(100) NOT NULL,
    phone character varying(20)
);


ALTER TABLE public.person OWNER TO akall;

--
-- Name: property; Type: TABLE; Schema: public; Owner: akall
--

CREATE TABLE public.property (
    property_id integer NOT NULL,
    landlord_id integer NOT NULL,
    address character varying(150) NOT NULL,
    city character varying(50) NOT NULL,
    state character(2) NOT NULL,
    zip character(5) NOT NULL,
    type character varying(20) NOT NULL,
    year_built integer,
    CONSTRAINT property_type_check CHECK (((type)::text = ANY ((ARRAY['apartment'::character varying, 'house'::character varying, 'townhouse'::character varying, 'condo'::character varying])::text[]))),
    CONSTRAINT property_year_built_check CHECK ((year_built > 1800))
);


ALTER TABLE public.property OWNER TO akall;

--
-- Name: review; Type: TABLE; Schema: public; Owner: akall
--

CREATE TABLE public.review (
    tenant_id integer NOT NULL,
    property_id integer NOT NULL,
    rating smallint NOT NULL,
    comment character varying(200),
    review_date date NOT NULL,
    CONSTRAINT review_rating_check CHECK (((rating >= 1) AND (rating <= 5)))
);


ALTER TABLE public.review OWNER TO akall;

--
-- Name: signs; Type: TABLE; Schema: public; Owner: akall
--

CREATE TABLE public.signs (
    tenant_id integer NOT NULL,
    lease_id integer NOT NULL
);


ALTER TABLE public.signs OWNER TO akall;

--
-- Name: tenant; Type: TABLE; Schema: public; Owner: akall
--

CREATE TABLE public.tenant (
    person_id integer NOT NULL,
    university character varying(100)
);


ALTER TABLE public.tenant OWNER TO akall;

--
-- Name: unit; Type: TABLE; Schema: public; Owner: akall
--

CREATE TABLE public.unit (
    property_id integer NOT NULL,
    unit_no character varying(10) NOT NULL,
    bedrooms integer NOT NULL,
    bathrooms numeric(3,1) NOT NULL,
    sqft integer,
    rent numeric(8,2) NOT NULL,
    status character varying(15) NOT NULL,
    predicted_rent numeric(8,2),
    CONSTRAINT unit_bathrooms_check CHECK ((bathrooms > (0)::numeric)),
    CONSTRAINT unit_bedrooms_check CHECK ((bedrooms >= 0)),
    CONSTRAINT unit_predicted_rent_check CHECK ((predicted_rent > (0)::numeric)),
    CONSTRAINT unit_rent_check CHECK ((rent > (0)::numeric)),
    CONSTRAINT unit_sqft_check CHECK ((sqft > 0)),
    CONSTRAINT unit_status_check CHECK (((status)::text = ANY ((ARRAY['available'::character varying, 'occupied'::character varying, 'maintenance'::character varying])::text[])))
);


ALTER TABLE public.unit OWNER TO akall;

--
-- Data for Name: landlord; Type: TABLE DATA; Schema: public; Owner: akall
--

COPY public.landlord (person_id, company_name) FROM stdin;
1	Brown Property Management
2	\N
3	Sun Devil Living
4	\N
5	\N
6	Sun Devil Housing
7	\N
8	Smith Rentals LLC
9	\N
10	Martinez Property Management
11	Sun Devil Housing
12	Owen Rentals LLC
\.


--
-- Data for Name: lease; Type: TABLE DATA; Schema: public; Owner: akall
--

COPY public.lease (lease_id, property_id, unit_no, start_date, end_date, monthly_rent, deposit, status) FROM stdin;
1	1	A	2024-08-01	2025-07-31	1530.00	1550.00	ended
2	1	A	2025-08-01	2026-07-31	1600.00	1600.00	ended
3	1	A	2026-08-01	2027-07-31	1665.00	1650.00	active
4	2	101	2024-08-01	2025-07-31	1260.00	650.00	ended
5	2	101	2025-08-01	2026-07-31	1315.00	650.00	ended
6	2	101	2026-08-01	2027-07-31	1370.00	700.00	active
7	2	102	2025-08-01	2026-07-31	1325.00	1300.00	ended
8	2	102	2026-08-01	2027-07-31	1380.00	700.00	active
9	2	103	2024-08-01	2025-07-31	1420.00	700.00	ended
10	2	103	2025-08-01	2026-07-31	1485.00	1500.00	ended
11	2	103	2026-08-01	2027-07-31	1545.00	750.00	active
12	2	104	2024-08-01	2025-07-31	1550.00	1550.00	ended
13	2	104	2025-08-01	2026-07-31	1620.00	1600.00	ended
14	3	101	2024-08-01	2025-07-31	1650.00	1650.00	ended
15	3	101	2025-08-01	2026-07-31	1725.00	1700.00	ended
16	3	101	2026-08-01	2027-07-31	1795.00	900.00	active
17	3	102	2025-08-01	2026-07-31	2305.00	1150.00	ended
18	3	102	2026-08-01	2027-07-31	2400.00	2400.00	active
19	3	201	2024-08-01	2025-07-31	1455.00	750.00	ended
20	3	201	2025-08-01	2026-07-31	1515.00	1500.00	ended
21	3	202	2024-08-01	2025-07-31	930.00	450.00	ended
22	3	202	2025-08-01	2026-07-31	970.00	950.00	ended
23	3	203	2026-08-01	2027-07-31	1935.00	1950.00	active
24	4	A	2024-08-01	2025-07-31	2135.00	2150.00	ended
25	4	A	2025-08-01	2026-07-31	2225.00	2200.00	ended
26	5	A	2024-08-01	2025-07-31	2040.00	1000.00	ended
27	5	A	2026-08-01	2027-07-31	2220.00	1100.00	active
28	6	1	2026-08-01	2027-07-31	1420.00	1400.00	active
29	6	3	2024-08-01	2025-07-31	1450.00	1450.00	ended
30	6	3	2025-08-01	2026-07-31	1510.00	750.00	ended
31	6	3	2026-08-01	2027-07-31	1575.00	1600.00	active
32	6	4	2024-08-01	2025-07-31	1435.00	1450.00	ended
33	6	4	2026-08-01	2027-07-31	1560.00	800.00	active
34	7	101	2025-08-01	2026-07-31	1855.00	1850.00	ended
35	7	101	2026-08-01	2027-07-31	1930.00	1950.00	active
36	7	102	2026-08-01	2027-07-31	1395.00	700.00	active
37	8	101	2025-08-01	2026-07-31	1095.00	550.00	ended
38	8	102	2026-08-01	2027-07-31	2245.00	1100.00	active
39	9	1	2024-08-01	2025-07-31	1680.00	850.00	ended
40	9	1	2025-08-01	2026-07-31	1750.00	1750.00	ended
41	9	1	2026-08-01	2027-07-31	1825.00	900.00	active
42	9	2	2025-08-01	2026-07-31	2315.00	1150.00	ended
43	9	2	2026-08-01	2027-07-31	2410.00	1200.00	active
44	9	3	2024-08-01	2025-07-31	1715.00	1700.00	ended
45	9	3	2025-08-01	2026-07-31	1790.00	900.00	ended
46	9	4	2024-08-01	2025-07-31	1925.00	1900.00	ended
47	9	4	2026-08-01	2027-07-31	2090.00	2100.00	active
48	10	A	2025-08-01	2026-07-31	1880.00	950.00	ended
49	11	101	2024-08-01	2025-07-31	1655.00	850.00	ended
50	11	101	2025-08-01	2026-07-31	1730.00	1750.00	ended
51	11	101	2026-08-01	2027-07-31	1800.00	1800.00	active
52	11	102	2025-08-01	2026-07-31	1100.00	550.00	ended
53	11	103	2024-08-01	2025-07-31	1580.00	1600.00	ended
54	11	104	2024-08-01	2025-07-31	1030.00	1050.00	ended
55	11	104	2026-08-01	2027-07-31	1120.00	550.00	active
56	12	101	2024-08-01	2025-07-31	1505.00	1500.00	ended
57	12	101	2025-08-01	2026-07-31	1570.00	1550.00	ended
58	12	101	2026-08-01	2027-07-31	1635.00	800.00	active
59	12	102	2025-08-01	2026-07-31	1335.00	650.00	ended
60	12	102	2026-08-01	2027-07-31	1390.00	1400.00	active
61	12	103	2024-08-01	2025-07-31	1235.00	1250.00	ended
62	12	103	2025-08-01	2026-07-31	1290.00	1300.00	ended
63	12	104	2025-08-01	2026-07-31	1700.00	850.00	ended
64	12	104	2026-08-01	2027-07-31	1770.00	900.00	active
65	13	A	2024-08-01	2025-07-31	1710.00	1700.00	ended
66	13	A	2025-08-01	2026-07-31	1785.00	900.00	ended
67	13	A	2026-08-01	2027-07-31	1860.00	1850.00	active
68	14	A	2024-08-01	2025-07-31	2615.00	2600.00	ended
69	14	A	2025-08-01	2026-07-31	2725.00	2700.00	ended
70	14	A	2026-08-01	2027-07-31	2840.00	1400.00	active
71	15	102	2024-08-01	2025-07-31	1420.00	1400.00	ended
72	15	102	2025-08-01	2026-07-31	1485.00	1500.00	ended
73	15	102	2026-08-01	2027-07-31	1545.00	750.00	active
74	15	103	2024-08-01	2025-07-31	1215.00	1200.00	ended
75	15	103	2025-08-01	2026-07-31	1265.00	650.00	ended
76	15	104	2024-08-01	2025-07-31	1155.00	1150.00	ended
77	15	104	2025-08-01	2026-07-31	1205.00	600.00	ended
78	15	104	2026-08-01	2027-07-31	1255.00	1250.00	active
79	16	A	2024-08-01	2025-07-31	1650.00	800.00	ended
80	16	A	2025-08-01	2026-07-31	1725.00	1700.00	ended
81	17	A	2025-08-01	2026-07-31	2160.00	2150.00	ended
82	17	A	2026-08-01	2027-07-31	2250.00	1100.00	active
83	18	101	2024-08-01	2025-07-31	1640.00	1650.00	ended
84	18	101	2025-08-01	2026-07-31	1710.00	850.00	ended
85	18	102	2024-08-01	2025-07-31	1615.00	800.00	ended
86	18	102	2025-08-01	2026-07-31	1685.00	850.00	ended
87	18	102	2026-08-01	2027-07-31	1755.00	1750.00	active
88	19	101	2025-08-01	2026-07-31	1500.00	1500.00	ended
89	19	101	2026-08-01	2027-07-31	1560.00	800.00	active
90	19	102	2024-08-01	2025-07-31	965.00	500.00	ended
91	19	102	2025-08-01	2026-07-31	1010.00	1000.00	ended
92	19	102	2026-08-01	2027-07-31	1050.00	500.00	active
93	19	103	2024-08-01	2025-07-31	1525.00	1500.00	ended
94	20	101	2025-08-01	2026-07-31	1390.00	700.00	ended
95	20	101	2026-08-01	2027-07-31	1450.00	1450.00	active
96	20	102	2024-08-01	2025-07-31	2185.00	1100.00	ended
97	20	102	2026-08-01	2027-07-31	2375.00	1200.00	active
98	20	103	2024-08-01	2025-07-31	2145.00	1050.00	ended
99	20	103	2025-08-01	2026-07-31	2235.00	2250.00	ended
100	20	103	2026-08-01	2027-07-31	2330.00	1150.00	active
101	20	104	2025-08-01	2026-07-31	1295.00	1300.00	ended
102	20	104	2026-08-01	2027-07-31	1350.00	700.00	active
103	21	A	2024-08-01	2025-07-31	2485.00	1250.00	ended
104	21	A	2025-08-01	2026-07-31	2590.00	1300.00	ended
105	21	A	2026-08-01	2027-07-31	2700.00	1350.00	active
106	22	101	2025-08-01	2026-07-31	2180.00	2200.00	ended
107	22	102	2024-08-01	2025-07-31	1465.00	1450.00	ended
108	22	102	2025-08-01	2026-07-31	1525.00	1500.00	ended
109	22	103	2025-08-01	2026-07-31	1140.00	550.00	ended
110	22	103	2026-08-01	2027-07-31	1190.00	1200.00	active
111	22	104	2025-08-01	2026-07-31	1370.00	1350.00	ended
112	22	104	2026-08-01	2027-07-31	1425.00	700.00	active
113	22	201	2024-08-01	2025-07-31	2120.00	2100.00	ended
114	22	201	2025-08-01	2026-07-31	2215.00	1100.00	ended
115	22	202	2025-08-01	2026-07-31	1335.00	650.00	ended
116	22	203	2024-08-01	2025-07-31	2155.00	2150.00	ended
117	22	203	2025-08-01	2026-07-31	2250.00	2250.00	ended
118	22	204	2026-08-01	2027-07-31	1150.00	600.00	active
119	23	101	2024-08-01	2025-07-31	1835.00	900.00	ended
120	23	101	2025-08-01	2026-07-31	1915.00	950.00	ended
121	23	102	2025-08-01	2026-07-31	1350.00	700.00	ended
122	23	102	2026-08-01	2027-07-31	1405.00	1400.00	active
123	24	101	2025-08-01	2026-07-31	1130.00	1150.00	ended
124	24	101	2026-08-01	2027-07-31	1175.00	1200.00	active
125	24	102	2025-08-01	2026-07-31	1230.00	1250.00	ended
126	24	102	2026-08-01	2027-07-31	1280.00	1300.00	active
\.


--
-- Data for Name: maintenance_request; Type: TABLE DATA; Schema: public; Owner: akall
--

COPY public.maintenance_request (request_id, tenant_id, property_id, unit_no, description, status, submitted_date, resolved_date, cost, ai_category, ai_urgency) FROM stdin;
1	33	1	A	Refrigerator is not cooling	resolved	2024-08-28	2024-08-31	206.00	appliance	high
2	33	1	A	Burning smell coming from a wall outlet	resolved	2024-08-20	2024-08-20	194.00	electrical	emergency
3	59	1	A	Toilet keeps running after flushing	resolved	2026-05-08	2026-05-21	91.00	plumbing	low
4	42	1	A	Burning smell coming from a wall outlet	in_progress	2026-10-11	\N	\N	electrical	emergency
5	118	1	A	Seeing cockroaches in the kitchen	resolved	2026-08-28	2026-09-02	176.00	pest	medium
6	122	2	101	Smoke detector keeps chirping	resolved	2024-10-21	2024-10-23	30.00	other	medium
7	122	2	101	Parking gate remote stopped working	resolved	2025-05-02	2025-05-08	50.00	other	low
8	87	2	101	Pipe burst under the bathroom sink and water is flooding the floor	resolved	2026-01-11	2026-01-11	303.00	plumbing	emergency
9	87	2	101	Bathroom drain is clogged and water is backing up	resolved	2025-09-30	2025-10-07	173.00	plumbing	medium
10	87	2	101	Thermostat screen is blank	resolved	2026-05-25	2026-06-01	372.00	hvac	medium
11	111	2	101	Thermostat screen is blank	resolved	2026-10-19	2026-10-21	444.00	hvac	medium
12	111	2	101	Toilet keeps running after flushing	resolved	2026-09-16	2026-09-21	89.00	plumbing	low
13	107	2	102	Front door lock is broken and the door won't close	resolved	2026-03-03	2026-03-05	271.00	structural	high
14	107	2	102	Ceiling has a water stain that is growing	resolved	2025-09-11	2025-09-13	452.00	structural	medium
15	107	2	102	Oven does not heat up	resolved	2025-09-02	2025-09-07	479.00	appliance	medium
16	29	2	102	Window in the bedroom is cracked	resolved	2026-08-25	2026-09-01	435.00	structural	medium
17	80	2	103	Refrigerator is not cooling	resolved	2024-09-22	2024-09-25	390.00	appliance	high
18	115	2	103	Water heater stopped working, no hot water	resolved	2024-08-16	2024-08-18	265.00	plumbing	high
19	80	2	103	Thermostat screen is blank	resolved	2025-03-15	2025-03-20	216.00	hvac	medium
20	69	2	103	Air filter needs replacing, vents are dusty	resolved	2026-06-09	2026-06-15	641.00	hvac	low
21	69	2	103	Window in the bedroom is cracked	resolved	2025-08-14	2025-08-19	205.00	structural	medium
22	14	2	104	Smoke detector keeps chirping	resolved	2024-09-25	2024-10-01	55.00	other	medium
23	14	2	104	Ceiling has a water stain that is growing	resolved	2025-06-19	2025-06-23	536.00	structural	medium
24	93	2	104	Bathroom drain is clogged and water is backing up	resolved	2025-12-15	2025-12-21	400.00	plumbing	medium
25	26	3	101	Seeing cockroaches in the kitchen	resolved	2026-08-29	2026-09-02	162.00	pest	medium
26	26	3	101	Kitchen sink is leaking under the cabinet	resolved	2026-09-06	2026-09-09	277.00	plumbing	medium
27	100	3	102	Scorpion found in the bathroom	resolved	2025-08-18	2025-08-20	246.00	pest	high
28	100	3	102	Air filter needs replacing, vents are dusty	resolved	2026-06-28	2026-07-05	783.00	hvac	low
29	102	3	102	Ceiling has a water stain that is growing	resolved	2026-09-12	2026-09-14	193.00	structural	medium
30	27	3	102	Ants coming in through the patio door	resolved	2026-09-21	2026-10-04	234.00	pest	low
31	31	3	201	AC stopped working completely, apartment is over 90 degrees	resolved	2025-05-09	2025-05-10	678.00	hvac	emergency
32	31	3	201	AC stopped working completely, apartment is over 90 degrees	resolved	2025-06-22	2025-06-22	421.00	hvac	emergency
33	121	3	201	Washer leaks water during the spin cycle	resolved	2025-10-15	2025-10-18	348.00	appliance	medium
34	121	3	201	Outlet in the bedroom stopped working	resolved	2025-10-17	2025-10-20	301.00	electrical	low
35	17	3	202	Refrigerator is not cooling	resolved	2025-04-29	2025-04-30	274.00	appliance	high
36	37	3	202	Kitchen sink is leaking under the cabinet	resolved	2026-05-31	2026-06-06	209.00	plumbing	medium
37	83	3	203	Bathroom drain is clogged and water is backing up	resolved	2026-08-22	2026-08-29	113.00	plumbing	medium
38	15	4	A	Thermostat screen is blank	resolved	2025-09-23	2025-09-26	286.00	hvac	medium
39	53	5	A	Washer leaks water during the spin cycle	resolved	2025-06-27	2025-07-03	309.00	appliance	medium
40	127	5	A	AC stopped working completely, apartment is over 90 degrees	resolved	2026-09-04	2026-09-05	652.00	hvac	emergency
41	127	5	A	Breaker keeps tripping when the microwave runs	resolved	2026-09-20	2026-09-22	209.00	electrical	medium
42	68	6	3	Seeing cockroaches in the kitchen	resolved	2025-06-10	2025-06-14	224.00	pest	medium
43	38	6	3	Smoke detector keeps chirping	resolved	2025-11-03	2025-11-09	88.00	other	medium
44	28	6	3	Air filter needs replacing, vents are dusty	resolved	2026-09-05	2026-09-08	450.00	hvac	low
45	28	6	3	Ceiling has a water stain that is growing	in_progress	2026-10-30	\N	\N	structural	medium
46	108	6	3	Dishwasher does not drain	resolved	2026-08-15	2026-08-24	496.00	appliance	low
47	77	6	4	Breaker keeps tripping when the microwave runs	resolved	2026-10-03	2026-10-09	160.00	electrical	medium
48	29	7	101	Oven does not heat up	resolved	2026-07-09	2026-07-12	494.00	appliance	medium
49	115	7	101	Burning smell coming from a wall outlet	resolved	2026-08-10	2026-08-10	223.00	electrical	emergency
50	115	7	101	Front door lock is broken and the door won't close	in_progress	2026-10-28	\N	\N	structural	high
51	78	7	101	Kitchen sink is leaking under the cabinet	resolved	2026-08-31	2026-09-07	197.00	plumbing	medium
52	44	8	102	Toilet keeps running after flushing	resolved	2026-10-15	2026-10-28	371.00	plumbing	low
53	120	9	1	Kitchen sink is leaking under the cabinet	resolved	2025-01-23	2025-01-28	126.00	plumbing	medium
54	110	9	1	Refrigerator is not cooling	resolved	2025-08-05	2025-08-07	343.00	appliance	high
55	124	9	2	AC stopped working completely, apartment is over 90 degrees	resolved	2026-05-27	2026-05-27	526.00	hvac	emergency
56	124	9	2	Kitchen sink is leaking under the cabinet	resolved	2025-11-16	2025-11-22	410.00	plumbing	medium
57	59	9	2	Pipe burst under the bathroom sink and water is flooding the floor	resolved	2026-10-01	2026-10-01	353.00	plumbing	emergency
58	20	9	3	Air filter needs replacing, vents are dusty	resolved	2024-12-28	2025-01-01	591.00	hvac	low
59	68	9	3	Kitchen sink is leaking under the cabinet	resolved	2025-11-08	2025-11-15	92.00	plumbing	medium
60	68	9	3	Dishwasher does not drain	resolved	2025-12-19	2026-01-01	196.00	appliance	low
61	111	9	4	AC stopped working completely, apartment is over 90 degrees	resolved	2025-05-04	2025-05-05	705.00	hvac	emergency
62	23	9	4	Kitchen sink is leaking under the cabinet	resolved	2026-10-05	2026-10-09	92.00	plumbing	medium
63	51	10	A	Burning smell coming from a wall outlet	resolved	2026-02-19	2026-02-19	277.00	electrical	emergency
64	51	10	A	Bathroom drain is clogged and water is backing up	resolved	2025-11-05	2025-11-12	345.00	plumbing	medium
65	101	10	A	Water heater stopped working, no hot water	resolved	2026-06-20	2026-06-23	146.00	plumbing	high
66	62	11	101	Dishwasher does not drain	resolved	2026-01-25	2026-02-08	306.00	appliance	low
67	79	11	104	Lights flicker in the living room	resolved	2025-04-06	2025-04-10	306.00	electrical	medium
68	79	11	104	Thermostat screen is blank	resolved	2025-03-17	2025-03-23	526.00	hvac	medium
69	130	12	101	Oven does not heat up	resolved	2024-12-13	2024-12-19	486.00	appliance	medium
70	130	12	101	Washer leaks water during the spin cycle	resolved	2025-06-19	2025-06-25	236.00	appliance	medium
71	35	12	101	Water heater stopped working, no hot water	resolved	2026-09-15	2026-09-16	299.00	plumbing	high
72	35	12	101	Bathroom drain is clogged and water is backing up	resolved	2026-08-25	2026-08-27	104.00	plumbing	medium
73	95	12	102	Breaker keeps tripping when the microwave runs	resolved	2026-04-24	2026-04-28	348.00	electrical	medium
74	95	12	102	Kitchen sink is leaking under the cabinet	resolved	2025-10-28	2025-10-30	428.00	plumbing	medium
75	94	12	102	Air filter needs replacing, vents are dusty	in_progress	2026-10-26	\N	\N	hvac	low
76	94	12	103	Burning smell coming from a wall outlet	resolved	2024-08-24	2024-08-25	95.00	electrical	emergency
77	94	12	103	Bathroom drain is clogged and water is backing up	resolved	2024-11-05	2024-11-11	445.00	plumbing	medium
78	26	12	104	Ceiling has a water stain that is growing	resolved	2025-12-24	2025-12-31	645.00	structural	medium
79	26	12	104	Bathroom drain is clogged and water is backing up	resolved	2026-04-14	2026-04-16	294.00	plumbing	medium
80	26	12	104	AC stopped working completely, apartment is over 90 degrees	resolved	2025-11-26	2025-11-27	670.00	hvac	emergency
81	90	12	104	Bathroom drain is clogged and water is backing up	resolved	2026-10-30	2026-11-01	418.00	plumbing	medium
82	90	12	104	Ants coming in through the patio door	resolved	2026-08-06	2026-08-19	219.00	pest	low
83	57	13	A	Seeing cockroaches in the kitchen	resolved	2024-08-01	2024-08-06	118.00	pest	medium
84	67	13	A	Toilet keeps running after flushing	resolved	2025-05-07	2025-05-16	365.00	plumbing	low
85	16	13	A	AC stopped working completely, apartment is over 90 degrees	resolved	2025-11-01	2025-11-01	570.00	hvac	emergency
86	67	14	A	Kitchen sink is leaking under the cabinet	resolved	2026-08-07	2026-08-11	98.00	plumbing	medium
87	67	14	A	Dishwasher does not drain	resolved	2026-08-15	2026-08-23	218.00	appliance	low
88	89	15	102	Toilet keeps running after flushing	resolved	2025-10-05	2025-10-15	372.00	plumbing	low
89	123	15	102	Window in the bedroom is cracked	resolved	2026-08-06	2026-08-09	511.00	structural	medium
90	123	15	102	Kitchen sink is leaking under the cabinet	resolved	2026-08-19	2026-08-22	158.00	plumbing	medium
91	63	15	103	Refrigerator is not cooling	resolved	2025-03-02	2025-03-05	365.00	appliance	high
92	63	15	103	Thermostat screen is blank	resolved	2025-05-23	2025-05-26	691.00	hvac	medium
93	42	15	103	Dishwasher does not drain	resolved	2026-02-09	2026-02-22	326.00	appliance	low
94	42	15	103	Seeing cockroaches in the kitchen	resolved	2026-02-14	2026-02-18	214.00	pest	medium
95	42	15	103	Air filter needs replacing, vents are dusty	resolved	2025-10-05	2025-10-15	743.00	hvac	low
96	53	16	A	Kitchen sink is leaking under the cabinet	resolved	2025-08-04	2025-08-08	122.00	plumbing	medium
97	18	16	A	Kitchen sink is leaking under the cabinet	resolved	2025-08-30	2025-09-05	371.00	plumbing	medium
98	73	17	A	Dishwasher does not drain	resolved	2026-09-26	2026-10-08	335.00	appliance	low
99	66	18	101	Oven does not heat up	resolved	2026-05-03	2026-05-08	270.00	appliance	medium
100	66	18	101	Washer leaks water during the spin cycle	resolved	2025-12-19	2025-12-22	131.00	appliance	medium
101	31	18	102	Front door lock is broken and the door won't close	resolved	2025-10-20	2025-10-21	398.00	structural	high
102	120	19	101	Refrigerator is not cooling	resolved	2025-10-30	2025-10-31	528.00	appliance	high
103	38	19	101	Refrigerator is not cooling	resolved	2026-10-06	2026-10-08	530.00	appliance	high
104	117	19	101	Outlet in the bedroom stopped working	resolved	2026-09-09	2026-09-23	263.00	electrical	low
105	117	19	101	Bathroom drain is clogged and water is backing up	resolved	2026-08-08	2026-08-11	246.00	plumbing	medium
106	81	19	102	Seeing cockroaches in the kitchen	resolved	2024-10-31	2024-11-07	219.00	pest	medium
107	28	19	102	Oven does not heat up	resolved	2025-11-13	2025-11-19	430.00	appliance	medium
108	129	19	102	Smoke detector keeps chirping	resolved	2026-10-05	2026-10-07	40.00	other	medium
109	129	19	102	Toilet keeps running after flushing	resolved	2026-10-06	2026-10-18	390.00	plumbing	low
110	38	19	103	AC stopped working completely, apartment is over 90 degrees	resolved	2025-06-27	2025-06-28	122.00	hvac	emergency
111	38	19	103	Outlet in the bedroom stopped working	resolved	2025-06-19	2025-06-24	167.00	electrical	low
112	114	20	101	Water heater stopped working, no hot water	resolved	2026-05-16	2026-05-19	170.00	plumbing	high
113	57	20	101	Scorpion found in the bathroom	resolved	2026-09-27	2026-09-30	167.00	pest	high
114	57	20	101	Dishwasher does not drain	open	2026-11-05	\N	\N	appliance	low
115	57	20	101	AC is blowing warm air	in_progress	2026-10-16	\N	\N	hvac	high
116	92	20	102	Seeing cockroaches in the kitchen	open	2026-08-15	\N	\N	pest	medium
117	58	20	103	Water heater stopped working, no hot water	resolved	2024-08-30	2024-09-01	126.00	plumbing	high
118	124	20	103	Ants coming in through the patio door	resolved	2024-11-17	2024-11-25	89.00	pest	low
119	20	20	103	Ants coming in through the patio door	resolved	2026-01-29	2026-02-10	139.00	pest	low
120	20	20	103	Mailbox key is missing	resolved	2025-08-10	2025-08-18	49.00	other	low
121	20	20	103	Smoke detector keeps chirping	resolved	2025-11-18	2025-11-20	77.00	other	medium
122	62	20	103	Refrigerator is not cooling	resolved	2026-08-13	2026-08-15	588.00	appliance	high
123	86	20	104	AC is blowing warm air	open	2026-10-16	\N	\N	hvac	high
124	76	21	A	Washer leaks water during the spin cycle	resolved	2026-03-12	2026-03-15	499.00	appliance	medium
125	55	21	A	Ants coming in through the patio door	resolved	2026-08-20	2026-09-03	162.00	pest	low
126	55	21	A	Oven does not heat up	resolved	2026-08-12	2026-08-14	86.00	appliance	medium
127	86	22	101	Mailbox key is missing	resolved	2026-03-31	2026-04-07	54.00	other	low
128	98	22	102	Outlet in the bedroom stopped working	resolved	2025-05-28	2025-06-03	277.00	electrical	low
129	98	22	102	Kitchen sink is leaking under the cabinet	resolved	2025-05-06	2025-05-13	247.00	plumbing	medium
130	56	22	102	Pipe burst under the bathroom sink and water is flooding the floor	resolved	2026-01-20	2026-01-21	285.00	plumbing	emergency
131	56	22	102	Pipe burst under the bathroom sink and water is flooding the floor	resolved	2026-04-19	2026-04-20	416.00	plumbing	emergency
132	82	22	103	Refrigerator is not cooling	resolved	2026-08-12	2026-08-13	509.00	appliance	high
133	82	22	103	Toilet keeps running after flushing	resolved	2026-08-17	2026-08-30	123.00	plumbing	low
134	82	22	103	Bathroom drain is clogged and water is backing up	resolved	2026-09-30	2026-10-04	412.00	plumbing	medium
135	52	22	201	Kitchen sink is leaking under the cabinet	resolved	2025-04-21	2025-04-27	143.00	plumbing	medium
136	32	22	201	Kitchen sink is leaking under the cabinet	resolved	2026-03-01	2026-03-06	195.00	plumbing	medium
137	32	22	201	Burning smell coming from a wall outlet	resolved	2025-09-06	2025-09-07	200.00	electrical	emergency
138	14	22	203	Pipe burst under the bathroom sink and water is flooding the floor	resolved	2026-07-29	2026-07-30	233.00	plumbing	emergency
139	74	23	101	Seeing cockroaches in the kitchen	resolved	2025-06-02	2025-06-07	76.00	pest	medium
140	24	23	101	Burning smell coming from a wall outlet	resolved	2025-04-11	2025-04-12	294.00	electrical	emergency
141	74	23	101	Thermostat screen is blank	resolved	2024-12-07	2024-12-13	559.00	hvac	medium
142	91	23	102	Water heater stopped working, no hot water	resolved	2026-08-12	2026-08-13	449.00	plumbing	high
143	94	24	101	Burning smell coming from a wall outlet	resolved	2026-06-07	2026-06-08	304.00	electrical	emergency
144	46	24	101	Window in the bedroom is cracked	resolved	2026-10-18	2026-10-25	687.00	structural	medium
145	46	24	101	Scorpion found in the bathroom	resolved	2026-09-28	2026-09-30	139.00	pest	high
146	113	24	102	Pipe burst under the bathroom sink and water is flooding the floor	resolved	2026-07-10	2026-07-11	184.00	plumbing	emergency
147	79	24	102	Thermostat screen is blank	resolved	2026-09-25	2026-10-01	146.00	hvac	medium
148	57	20	101	The AC stopped working and it's 110 degrees inside.	resolved	2026-12-06	2026-12-06	234.00	hvac	emergency
\.


--
-- Data for Name: person; Type: TABLE DATA; Schema: public; Owner: akall
--

COPY public.person (person_id, name, email, phone) FROM stdin;
1	Karl Page	karl@example.com	(623) 259-2745
2	Danny Lee	danny@example.com	(480) 778-4201
3	Charles Wolfe	charles@example.com	(480) 814-3893
4	William Santos	william@example.com	(602) 498-5614
5	Ricardo Sloan	ricardo.sloan57@example.com	(602) 671-9927
6	Jeffrey Huber	jeffrey.huber16@example.com	(623) 647-7447
7	Stefanie Oneill	stefanie.oneill20@example.com	(623) 396-7232
8	Edward Lee	edward.lee83@example.com	(623) 852-1739
9	Dawn Walsh	dawn.walsh90@example.com	(623) 333-8219
10	Amy Alexander	amy.alexander86@example.com	(480) 908-9106
11	Heather Simpson	heather.simpson98@example.com	(623) 759-8957
12	Todd Green	todd.green66@example.com	(623) 925-8803
13	Thomas Coleman	thomas@example.com	(480) 672-2225
14	Jared Johnson	jared@example.com	(623) 963-1995
15	Charles Gray	charles.gray34@example.com	(623) 938-9544
16	Amanda Brown	amanda@example.com	(602) 591-7312
17	Edward Buchanan	edward.buchanan86@example.com	(623) 574-5662
18	Deborah Boyd	deborah.boyd65@example.com	(602) 368-2758
19	Brittany Snyder	brittany.snyder93@example.com	(602) 319-5372
20	Paul Taylor	paul.taylor25@example.com	(480) 556-2869
21	Elizabeth Aguilar	elizabeth@example.com	(602) 701-7900
22	Justin Macdonald	justin.macdonald79@example.com	(480) 717-2651
23	William Martin	william.martin29@example.com	(480) 300-9085
24	Jennifer King	jennifer.king24@example.com	(480) 627-9134
25	Jennifer Wilson	jennifer.wilson33@example.com	(623) 467-8217
26	Thomas Lee	thomas.lee27@example.com	(602) 470-5704
27	Michael Greene	michael.greene8@example.com	(623) 743-1552
28	Shannon Burns	shannon.burns58@example.com	(602) 230-6684
29	Robert Fischer	robert.fischer19@example.com	(623) 227-7546
30	Andrew Nunez	andrew.nunez36@example.com	(623) 689-3151
31	Craig Perez	craig.perez38@example.com	(480) 254-5328
32	John Snyder	john.snyder51@example.com	(602) 877-3352
33	Ashley Lopez	ashley.lopez76@example.com	(480) 972-4628
34	Robert Crawford	robert.crawford42@example.com	(602) 402-2846
35	Stephanie Bird	stephanie.bird84@example.com	(480) 316-4687
36	Krista Alexander	krista.alexander25@example.com	(602) 423-7683
37	Andrew Casey	andrew.casey95@example.com	(623) 992-4692
38	Rebecca Obrien	rebecca.obrien51@example.com	(602) 359-9174
39	Mark Brown	mark.brown21@example.com	(623) 698-3788
40	Alyssa Johnson	alyssa.johnson91@example.com	(602) 522-2453
41	Meghan Parker	meghan.parker43@example.com	(602) 656-5931
42	Michael Montes	michael.montes33@example.com	(623) 841-9008
43	Elizabeth Johnson	elizabeth.johnson9@example.com	(623) 559-8492
44	Sandra Ross	sandra.ross49@example.com	(602) 970-1241
45	Ashlee Burgess	ashlee.burgess53@example.com	(480) 435-7661
46	Michelle Brown	michelle.brown33@example.com	(602) 663-6227
47	Kelly Brown	kelly.brown94@example.com	(480) 573-3287
48	Joseph Luna	joseph.luna82@example.com	(623) 483-6573
49	Kyle Thomas	kyle.thomas45@example.com	(623) 681-2255
50	Brittany Davis	brittany.davis13@example.com	(623) 356-7814
51	Karen Walker	karen.walker72@example.com	(602) 762-8299
52	Selena Nelson	selena.nelson93@example.com	(602) 674-2258
53	Daniel Huff	daniel.huff16@example.com	(480) 501-4239
54	James Wilson	james.wilson95@example.com	(623) 341-6210
55	James Lee	james.lee23@example.com	(602) 635-6109
56	Jeffery Andrews	jeffery.andrews18@example.com	(480) 725-9118
57	Ricky Lopez	ricky@example.com	(623) 692-5993
58	Anna Ayala	anna.ayala91@example.com	(602) 858-5495
59	Barbara Perez	barbara.perez85@example.com	(623) 654-4337
60	Tracy Charles	tracy.charles1@example.com	(480) 384-6779
61	Eric Porter	eric.porter7@example.com	(602) 347-7189
62	Ricardo Benson	ricardo.benson89@example.com	(623) 230-2756
63	Sarah Collins	sarah.collins19@example.com	(602) 657-3676
64	Samantha Bush	samantha.bush68@example.com	(623) 367-6664
65	Leonard Moses	leonard.moses24@example.com	(602) 714-2511
66	Mark Mccormick	mark.mccormick73@example.com	(623) 504-1470
67	Kevin Ramirez	kevin.ramirez93@example.com	(623) 650-7430
68	Danielle Sims	danielle.sims41@example.com	(602) 871-9949
69	Vanessa Jones	vanessa.jones32@example.com	(602) 408-4080
70	Michael Oneill	michael.oneill5@example.com	(480) 427-2185
71	Nicholas Goodwin	nicholas.goodwin99@example.com	(602) 668-9030
72	Alexis Ward	alexis.ward90@example.com	(602) 677-6865
73	Lisa Hall	lisa.hall51@example.com	(602) 512-3005
74	Brenda Barber	brenda.barber15@example.com	(623) 650-2163
75	Monica Wade	monica.wade8@example.com	(623) 261-6067
76	Robin Bailey	robin.bailey54@example.com	(480) 713-3878
77	Sarah Harrison	sarah.harrison42@example.com	(623) 302-2868
78	Mary Sanchez	mary.sanchez79@example.com	(480) 977-4415
79	Julie Davidson	julie.davidson14@example.com	(480) 464-1185
80	Katherine Smith	katherine.smith79@example.com	(480) 628-2286
81	Paige Palmer	paige.palmer74@example.com	(480) 731-8292
82	Joshua Browning	joshua.browning85@example.com	(480) 322-1814
83	Gina Bailey	gina.bailey8@example.com	(480) 232-1880
84	Theodore Flynn	theodore.flynn26@example.com	(623) 549-5561
85	Craig Hernandez	craig.hernandez42@example.com	(480) 468-7859
86	Robert Miller	robert.miller69@example.com	(623) 268-8848
87	Stephanie Dunn	stephanie.dunn86@example.com	(480) 873-8018
88	Susan Santos	susan.santos91@example.com	(623) 520-6233
89	Jennifer Ford	jennifer.ford9@example.com	(623) 662-7292
90	Aaron Wilson	aaron.wilson84@example.com	(602) 382-3036
91	Christopher Gonzalez	christopher.gonzalez61@example.com	(602) 463-2712
92	Collin Curry	collin.curry29@example.com	(623) 533-3523
93	Louis Davis	louis.davis88@example.com	(602) 963-1762
94	Gerald Coleman	gerald.coleman20@example.com	(623) 835-3781
95	Nancy Taylor	nancy.taylor91@example.com	(623) 399-7819
96	James Simpson	james.simpson35@example.com	(480) 460-1002
97	Gregory Medina	gregory.medina36@example.com	(602) 860-8875
98	Kevin Lozano	kevin.lozano38@example.com	(480) 860-1153
99	Paul Hill	paul.hill42@example.com	(602) 238-7826
100	Debra Guerrero	debra.guerrero89@example.com	(480) 973-8849
101	Scott Mcpherson	scott.mcpherson8@example.com	(623) 608-4178
102	James Ferguson	james.ferguson84@example.com	(623) 996-9380
103	Jaime Gomez	jaime.gomez40@example.com	(602) 431-1567
104	Cole James	cole.james91@example.com	(480) 620-1253
105	Douglas Gray	douglas.gray8@example.com	(623) 953-7002
106	Angel Steele	angel.steele18@example.com	(602) 267-3430
107	Erin Silva	erin.silva52@example.com	(480) 652-7797
108	Tracy Thomas	tracy.thomas27@example.com	(623) 972-5396
109	Sara Martin	sara.martin63@example.com	(623) 673-4145
110	Bryan Leblanc	bryan.leblanc51@example.com	(602) 979-6425
111	Jessica Hood	jessica.hood40@example.com	(480) 437-7264
112	Devin Lopez	devin.lopez96@example.com	(480) 407-4393
113	Wayne Fleming	wayne.fleming21@example.com	(602) 498-1622
114	Gregg Carroll	gregg.carroll46@example.com	(602) 665-9529
115	Kenneth Hartman	kenneth.hartman30@example.com	(602) 471-8396
116	Jessica Novak	jessica.novak86@example.com	(623) 684-6427
117	Philip Vazquez	philip.vazquez68@example.com	(602) 722-9524
118	Michael Payne	michael.payne60@example.com	(623) 722-1451
119	Joseph Mitchell	joseph.mitchell28@example.com	(623) 281-5585
120	Jacob Bennett	jacob.bennett87@example.com	(623) 740-5966
121	Bob Jones	bob.jones61@example.com	(602) 317-8919
122	Megan Anthony	megan.anthony54@example.com	(623) 758-7644
123	Richard Andrews	richard.andrews8@example.com	(602) 320-9351
124	Michael Kirk	michael.kirk13@example.com	(623) 561-8467
125	Mark Salazar	mark.salazar45@example.com	(480) 260-2601
126	Michael Sherman	michael.sherman21@example.com	(623) 632-4405
127	Michael Manning	michael.manning1@example.com	(480) 230-4119
128	David Zimmerman	david.zimmerman97@example.com	(623) 956-8230
129	Catherine Giles	catherine.giles29@example.com	(623) 333-3568
130	Tammy Jones	tammy.jones7@example.com	(480) 635-9318
131	Jeffrey Hunter	jeffrey.hunter18@example.com	(623) 260-2312
132	Kristin Parker	kristin.parker75@example.com	(623) 760-4837
\.


--
-- Data for Name: property; Type: TABLE DATA; Schema: public; Owner: akall
--

COPY public.property (property_id, landlord_id, address, city, state, zip, type, year_built) FROM stdin;
1	1	2015 W University Dr	Mesa	AZ	85203	house	2022
2	2	1767 S Rural Rd	Tempe	AZ	85281	apartment	2018
3	3	1809 S Hardy Dr	Tempe	AZ	85282	apartment	2016
4	4	2005 E University Dr	Tempe	AZ	85281	house	1986
5	5	1250 W Ray Rd	Chandler	AZ	85224	house	2008
6	6	2603 S Alma School Rd	Mesa	AZ	85201	townhouse	1982
7	7	1088 E Southern Ave	Tempe	AZ	85281	apartment	2005
8	8	795 W Ray Rd	Chandler	AZ	85225	apartment	2009
9	9	372 E Broadway Rd	Tempe	AZ	85281	townhouse	2023
10	10	1858 W University Dr	Mesa	AZ	85201	house	1990
11	11	1479 N Dobson Rd	Mesa	AZ	85203	apartment	1986
12	12	788 E Camelback Rd	Scottsdale	AZ	85251	apartment	2000
13	6	1099 W Ray Rd	Chandler	AZ	85225	house	2022
14	5	2566 S McClintock Dr	Tempe	AZ	85283	house	1981
15	12	1604 E Roosevelt St	Phoenix	AZ	85006	apartment	2016
16	12	568 N Dobson Rd	Mesa	AZ	85201	house	1996
17	7	2571 S Mill Ave	Tempe	AZ	85282	house	1980
18	4	2314 E Southern Ave	Tempe	AZ	85281	apartment	1993
19	9	597 S Dorsey Ln	Tempe	AZ	85281	apartment	1981
20	4	218 E Broadway Rd	Tempe	AZ	85283	apartment	2018
21	10	2683 S Dorsey Ln	Tempe	AZ	85282	house	1977
22	2	2597 S Rural Rd	Tempe	AZ	85283	condo	2002
23	2	2981 W University Dr	Mesa	AZ	85203	apartment	2023
24	8	2727 S Dobson Rd	Chandler	AZ	85225	condo	1996
25	2	3242 R Uni s	Tempe	AZ	85288	apartment	\N
\.


--
-- Data for Name: review; Type: TABLE DATA; Schema: public; Owner: akall
--

COPY public.review (tenant_id, property_id, rating, comment, review_date) FROM stdin;
34	1	5	Great place, the landlord fixes things fast.	2026-09-09
118	1	3	Okay for the price. Walls are thin.	2026-10-27
63	1	5	Great place, the landlord fixes things fast.	2026-10-31
63	22	3	Okay for the price. Walls are thin.	2026-07-04
122	2	4	Good location and fair rent. Parking is a bit tight.	2025-08-22
122	22	4	Solid place overall, would rent again.	2026-05-10
111	9	5	Loved living here, close to campus and quiet.	2025-05-14
115	7	1	Repairs were ignored for weeks. Would not recommend.	2026-09-28
89	2	2	Rent went up but nothing was improved.	2026-09-18
89	15	2	Too many pest problems and slow responses.	2026-08-07
68	2	4	Solid place overall, would rent again.	2026-10-14
68	6	4	Nice unit, repairs took a few days but got done.	2025-08-10
102	2	4	Nice unit, repairs took a few days but got done.	2025-08-25
102	3	1	Repairs were ignored for weeks. Would not recommend.	2026-10-22
14	2	5	Best apartment I have rented near ASU.	2025-04-07
14	22	3	Average. AC struggled in the summer.	2026-07-24
61	3	2	Rent went up but nothing was improved.	2025-06-11
41	3	4	Nice unit, repairs took a few days but got done.	2026-07-23
16	13	4	Solid place overall, would rent again.	2026-06-27
27	3	1	Deposit was not returned without a clear reason.	2026-09-19
113	24	5	Loved living here, close to campus and quiet.	2026-06-06
121	3	1	Repairs were ignored for weeks. Would not recommend.	2026-06-05
74	23	4	Solid place overall, would rent again.	2025-04-17
17	3	1	Repairs were ignored for weeks. Would not recommend.	2025-08-16
83	3	4	Nice unit, repairs took a few days but got done.	2026-10-25
83	15	3	Okay for the price. Walls are thin.	2025-08-19
104	3	2	Too many pest problems and slow responses.	2026-10-08
60	4	4	Solid place overall, would rent again.	2026-07-16
53	5	4	Good location and fair rent. Parking is a bit tight.	2025-08-27
53	22	3	Okay for the price. Walls are thin.	2026-10-24
114	20	5	Great place, the landlord fixes things fast.	2026-04-11
127	5	5	Loved living here, close to campus and quiet.	2026-10-29
38	6	3	Decent but maintenance was slow.	2026-05-10
38	19	4	Good location and fair rent. Parking is a bit tight.	2025-07-07
75	7	3	Decent but maintenance was slow.	2026-09-19
77	6	2	Rent went up but nothing was improved.	2026-11-04
78	22	3	Average. AC struggled in the summer.	2025-06-17
98	8	4	Nice unit, repairs took a few days but got done.	2026-06-21
44	8	5	Loved living here, close to campus and quiet.	2026-10-24
96	8	5	Great place, the landlord fixes things fast.	2026-10-26
64	11	2	Too many pest problems and slow responses.	2026-10-31
64	22	2	Rent went up but nothing was improved.	2025-04-17
110	15	2	Rent went up but nothing was improved.	2026-10-20
54	9	3	Okay for the price. Walls are thin.	2025-04-26
124	20	3	Okay for the price. Walls are thin.	2025-07-19
19	13	5	Best apartment I have rented near ASU.	2026-10-04
20	20	2	Too many pest problems and slow responses.	2026-07-28
51	20	3	Decent but maintenance was slow.	2025-08-13
57	13	2	Too many pest problems and slow responses.	2025-08-07
82	11	4	Good location and fair rent. Parking is a bit tight.	2025-09-11
99	11	5	Great place, the landlord fixes things fast.	2025-04-15
130	12	4	Solid place overall, would rent again.	2025-05-18
81	19	5	Best apartment I have rented near ASU.	2025-06-11
35	12	4	Solid place overall, would rent again.	2026-10-13
95	13	4	Solid place overall, would rent again.	2026-09-15
25	22	5	Best apartment I have rented near ASU.	2026-10-18
90	14	5	Best apartment I have rented near ASU.	2026-09-03
39	15	3	Decent but maintenance was slow.	2026-05-22
73	16	3	Average. AC struggled in the summer.	2025-08-22
131	18	3	Okay for the price. Walls are thin.	2026-09-19
66	18	3	Average. AC struggled in the summer.	2026-06-10
58	19	5	Best apartment I have rented near ASU.	2026-07-23
32	20	5	Loved living here, close to campus and quiet.	2026-10-02
52	22	5	Best apartment I have rented near ASU.	2025-08-29
\.


--
-- Data for Name: signs; Type: TABLE DATA; Schema: public; Owner: akall
--

COPY public.signs (tenant_id, lease_id) FROM stdin;
33	1
59	2
34	2
118	3
42	3
63	3
122	4
87	5
111	6
107	7
29	8
115	9
80	9
69	10
89	11
68	11
102	12
14	12
93	13
102	13
61	14
41	15
26	16
100	17
16	18
102	18
27	18
113	19
31	19
121	20
74	20
17	21
37	22
83	23
104	23
128	24
43	24
15	25
60	25
103	25
53	26
114	26
127	27
43	28
65	28
68	29
38	30
108	31
28	31
75	32
125	32
77	33
29	34
78	35
115	35
75	36
98	37
44	38
96	38
120	39
29	39
64	40
110	40
101	41
54	41
124	42
59	43
19	44
20	44
68	45
54	46
111	46
23	47
51	48
101	48
87	49
40	49
105	49
62	50
57	50
33	51
64	51
30	51
19	52
82	53
101	53
99	53
79	54
69	55
130	56
81	57
35	58
95	59
94	60
94	61
25	62
26	63
90	64
57	65
67	65
16	66
95	67
19	67
23	68
55	69
90	69
67	70
83	71
56	71
39	72
89	72
123	73
110	73
63	74
42	75
13	76
43	77
107	78
39	79
73	79
47	79
53	80
18	80
131	81
24	81
13	81
49	82
73	82
131	83
49	83
66	84
65	85
31	86
127	86
131	87
103	87
58	88
120	88
117	89
38	89
81	90
28	91
129	92
38	93
114	94
57	95
51	96
112	96
74	97
32	97
92	97
124	98
58	98
20	99
62	100
40	101
86	102
22	103
33	104
76	104
55	105
86	106
98	107
64	107
63	108
56	108
122	109
82	110
112	111
25	112
78	113
52	113
62	113
45	114
32	114
132	115
18	116
14	117
53	118
74	119
24	119
50	120
67	120
99	120
84	121
91	122
94	123
46	124
113	125
79	126
\.


--
-- Data for Name: tenant; Type: TABLE DATA; Schema: public; Owner: akall
--

COPY public.tenant (person_id, university) FROM stdin;
13	Arizona State University
14	Grand Canyon University
15	Arizona State University
16	Arizona State University
17	Arizona State University
18	Arizona State University
19	Arizona State University
20	Arizona State University
21	Arizona State University
22	Arizona State University
23	Arizona State University
24	Arizona State University
25	Arizona State University
26	Arizona State University
27	Arizona State University
28	Arizona State University
29	Arizona State University
30	Arizona State University
31	Arizona State University
32	Arizona State University
33	Arizona State University
34	Mesa Community College
35	Arizona State University
36	Arizona State University
37	Arizona State University
38	Scottsdale Community College
39	Arizona State University
40	Scottsdale Community College
41	Mesa Community College
42	University of Arizona
43	Grand Canyon University
44	Arizona State University
45	Arizona State University
46	Arizona State University
47	Arizona State University
48	Arizona State University
49	Arizona State University
50	Arizona State University
51	Arizona State University
52	Arizona State University
53	Arizona State University
54	Mesa Community College
55	Mesa Community College
56	University of Arizona
57	Arizona State University
58	University of Arizona
59	Arizona State University
60	Arizona State University
61	Arizona State University
62	Arizona State University
63	Arizona State University
64	Arizona State University
65	Arizona State University
66	Arizona State University
67	Arizona State University
68	Arizona State University
69	Arizona State University
70	Arizona State University
71	Arizona State University
72	Arizona State University
73	Arizona State University
74	Arizona State University
75	Arizona State University
76	Arizona State University
77	Mesa Community College
78	Arizona State University
79	Arizona State University
80	Arizona State University
81	Arizona State University
82	Arizona State University
83	Arizona State University
84	Arizona State University
85	Scottsdale Community College
86	Grand Canyon University
87	Scottsdale Community College
88	Arizona State University
89	Arizona State University
90	Arizona State University
91	Grand Canyon University
92	Grand Canyon University
93	Arizona State University
94	Arizona State University
95	Arizona State University
96	Arizona State University
97	Mesa Community College
98	Arizona State University
99	Grand Canyon University
100	Mesa Community College
101	Arizona State University
102	Arizona State University
103	Arizona State University
104	Mesa Community College
105	Arizona State University
106	Arizona State University
107	Arizona State University
108	Arizona State University
109	Scottsdale Community College
110	Arizona State University
111	Mesa Community College
112	Mesa Community College
113	Arizona State University
114	Arizona State University
115	Arizona State University
116	Arizona State University
117	Arizona State University
118	Arizona State University
119	Mesa Community College
120	Scottsdale Community College
121	Arizona State University
122	Mesa Community College
123	Mesa Community College
124	Arizona State University
125	Arizona State University
126	Arizona State University
127	Arizona State University
128	Arizona State University
129	Arizona State University
130	Arizona State University
131	Grand Canyon University
132	Mesa Community College
\.


--
-- Data for Name: unit; Type: TABLE DATA; Schema: public; Owner: akall
--

COPY public.unit (property_id, unit_no, bedrooms, bathrooms, sqft, rent, status, predicted_rent) FROM stdin;
1	A	3	2.0	1406	1665.00	occupied	1690.00
2	101	1	1.0	644	1370.00	occupied	1320.00
2	102	1	1.0	707	1380.00	occupied	1495.00
2	103	2	2.0	1069	1545.00	occupied	1385.00
2	104	2	2.0	1074	1685.00	available	1755.00
3	101	2	2.0	976	1795.00	occupied	1845.00
3	102	3	2.0	1444	2400.00	occupied	2200.00
3	201	2	2.0	861	1580.00	available	1410.00
3	202	0	1.0	428	1010.00	available	1040.00
3	203	2	2.0	865	1935.00	occupied	1925.00
3	204	2	2.0	1048	1890.00	available	1930.00
4	A	3	2.0	1384	2320.00	available	2340.00
5	A	3	2.0	1339	2220.00	occupied	2275.00
6	1	2	2.0	886	1420.00	occupied	1425.00
6	2	2	2.0	905	1560.00	maintenance	1385.00
6	3	2	2.0	1000	1575.00	occupied	1670.00
6	4	2	2.0	1004	1560.00	occupied	1395.00
7	101	2	2.0	939	1930.00	occupied	2045.00
7	102	1	1.0	758	1395.00	occupied	1440.00
8	101	1	1.0	734	1140.00	available	1205.00
8	102	3	2.0	1459	2245.00	occupied	2210.00
9	1	2	2.0	893	1825.00	occupied	1725.00
9	2	3	2.0	1233	2410.00	occupied	2480.00
9	3	2	2.0	942	1865.00	available	1655.00
9	4	3	2.0	1428	2090.00	occupied	1940.00
10	A	3	2.0	1334	1960.00	available	1835.00
11	101	3	2.0	1172	1800.00	occupied	1975.00
11	102	1	1.0	735	1145.00	available	1045.00
11	103	3	2.0	1263	1720.00	available	1815.00
11	104	1	1.0	667	1120.00	occupied	1175.00
12	101	1	1.0	655	1635.00	occupied	1710.00
12	102	1	1.0	666	1390.00	occupied	1440.00
12	103	0	1.0	422	1345.00	available	1300.00
12	104	2	2.0	1048	1770.00	occupied	1830.00
13	A	3	2.0	1217	1860.00	occupied	1735.00
14	A	4	3.0	1855	2840.00	occupied	2460.00
15	101	0	1.0	427	915.00	available	805.00
15	102	2	2.0	952	1545.00	occupied	1385.00
15	103	1	1.0	605	1320.00	available	1445.00
15	104	1	1.0	731	1255.00	occupied	1215.00
16	A	3	2.0	1368	1795.00	available	1755.00
17	A	3	2.0	1396	2250.00	occupied	2095.00
18	101	2	2.0	939	1780.00	available	1635.00
18	102	2	2.0	1071	1755.00	occupied	1860.00
19	101	2	2.0	958	1560.00	occupied	1670.00
19	102	0	1.0	473	1050.00	occupied	975.00
19	103	2	2.0	1016	1655.00	available	1675.00
20	101	1	1.0	761	1450.00	occupied	1280.00
20	102	3	2.0	1158	2375.00	occupied	2630.00
20	103	3	2.0	1445	2330.00	occupied	2455.00
20	104	1	1.0	762	1350.00	occupied	1175.00
21	A	4	3.0	1809	2700.00	occupied	2700.00
22	101	3	2.0	1245	2270.00	maintenance	2030.00
22	102	2	2.0	1094	1590.00	available	1655.00
22	103	1	1.0	677	1190.00	occupied	1105.00
22	104	1	1.0	720	1425.00	occupied	1550.00
22	201	3	2.0	1150	2305.00	available	2020.00
22	202	1	1.0	750	1390.00	available	1260.00
22	203	3	2.0	1238	2345.00	available	2620.00
22	204	1	1.0	669	1150.00	occupied	1005.00
23	101	3	2.0	1349	1995.00	available	2065.00
23	102	2	2.0	1033	1405.00	occupied	1490.00
24	101	1	1.0	718	1175.00	occupied	1090.00
24	102	1	1.0	702	1280.00	occupied	1145.00
\.


--
-- Name: landlord landlord_pkey; Type: CONSTRAINT; Schema: public; Owner: akall
--

ALTER TABLE ONLY public.landlord
    ADD CONSTRAINT landlord_pkey PRIMARY KEY (person_id);


--
-- Name: lease lease_pkey; Type: CONSTRAINT; Schema: public; Owner: akall
--

ALTER TABLE ONLY public.lease
    ADD CONSTRAINT lease_pkey PRIMARY KEY (lease_id);


--
-- Name: maintenance_request maintenance_request_pkey; Type: CONSTRAINT; Schema: public; Owner: akall
--

ALTER TABLE ONLY public.maintenance_request
    ADD CONSTRAINT maintenance_request_pkey PRIMARY KEY (request_id);


--
-- Name: person person_email_key; Type: CONSTRAINT; Schema: public; Owner: akall
--

ALTER TABLE ONLY public.person
    ADD CONSTRAINT person_email_key UNIQUE (email);


--
-- Name: person person_pkey; Type: CONSTRAINT; Schema: public; Owner: akall
--

ALTER TABLE ONLY public.person
    ADD CONSTRAINT person_pkey PRIMARY KEY (person_id);


--
-- Name: property property_pkey; Type: CONSTRAINT; Schema: public; Owner: akall
--

ALTER TABLE ONLY public.property
    ADD CONSTRAINT property_pkey PRIMARY KEY (property_id);


--
-- Name: review review_pkey; Type: CONSTRAINT; Schema: public; Owner: akall
--

ALTER TABLE ONLY public.review
    ADD CONSTRAINT review_pkey PRIMARY KEY (tenant_id, property_id);


--
-- Name: signs signs_pkey; Type: CONSTRAINT; Schema: public; Owner: akall
--

ALTER TABLE ONLY public.signs
    ADD CONSTRAINT signs_pkey PRIMARY KEY (tenant_id, lease_id);


--
-- Name: tenant tenant_pkey; Type: CONSTRAINT; Schema: public; Owner: akall
--

ALTER TABLE ONLY public.tenant
    ADD CONSTRAINT tenant_pkey PRIMARY KEY (person_id);


--
-- Name: unit unit_pkey; Type: CONSTRAINT; Schema: public; Owner: akall
--

ALTER TABLE ONLY public.unit
    ADD CONSTRAINT unit_pkey PRIMARY KEY (property_id, unit_no);


--
-- Name: landlord landlord_person_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: akall
--

ALTER TABLE ONLY public.landlord
    ADD CONSTRAINT landlord_person_id_fkey FOREIGN KEY (person_id) REFERENCES public.person(person_id) ON DELETE CASCADE;


--
-- Name: lease lease_property_id_unit_no_fkey; Type: FK CONSTRAINT; Schema: public; Owner: akall
--

ALTER TABLE ONLY public.lease
    ADD CONSTRAINT lease_property_id_unit_no_fkey FOREIGN KEY (property_id, unit_no) REFERENCES public.unit(property_id, unit_no);


--
-- Name: maintenance_request maintenance_request_property_id_unit_no_fkey; Type: FK CONSTRAINT; Schema: public; Owner: akall
--

ALTER TABLE ONLY public.maintenance_request
    ADD CONSTRAINT maintenance_request_property_id_unit_no_fkey FOREIGN KEY (property_id, unit_no) REFERENCES public.unit(property_id, unit_no);


--
-- Name: maintenance_request maintenance_request_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: akall
--

ALTER TABLE ONLY public.maintenance_request
    ADD CONSTRAINT maintenance_request_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.tenant(person_id);


--
-- Name: property property_landlord_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: akall
--

ALTER TABLE ONLY public.property
    ADD CONSTRAINT property_landlord_id_fkey FOREIGN KEY (landlord_id) REFERENCES public.landlord(person_id);


--
-- Name: review review_property_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: akall
--

ALTER TABLE ONLY public.review
    ADD CONSTRAINT review_property_id_fkey FOREIGN KEY (property_id) REFERENCES public.property(property_id) ON DELETE CASCADE;


--
-- Name: review review_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: akall
--

ALTER TABLE ONLY public.review
    ADD CONSTRAINT review_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.tenant(person_id);


--
-- Name: signs signs_lease_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: akall
--

ALTER TABLE ONLY public.signs
    ADD CONSTRAINT signs_lease_id_fkey FOREIGN KEY (lease_id) REFERENCES public.lease(lease_id) ON DELETE CASCADE;


--
-- Name: signs signs_tenant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: akall
--

ALTER TABLE ONLY public.signs
    ADD CONSTRAINT signs_tenant_id_fkey FOREIGN KEY (tenant_id) REFERENCES public.tenant(person_id);


--
-- Name: tenant tenant_person_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: akall
--

ALTER TABLE ONLY public.tenant
    ADD CONSTRAINT tenant_person_id_fkey FOREIGN KEY (person_id) REFERENCES public.person(person_id) ON DELETE CASCADE;


--
-- Name: unit unit_property_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: akall
--

ALTER TABLE ONLY public.unit
    ADD CONSTRAINT unit_property_id_fkey FOREIGN KEY (property_id) REFERENCES public.property(property_id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict OzPm1ZklODcGqyHYdjHdYQVmiSLwzS03wGzSIUtXwCbeOJWhdPHkUsqCWMRCbMA

