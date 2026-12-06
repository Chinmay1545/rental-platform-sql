import csv
import os
import random
from datetime import date, timedelta

from faker import Faker

SEED = 412
random.seed(SEED)
fake = Faker("en_US")
Faker.seed(SEED)

TODAY = date(2026, 11, 7)
OUT = os.path.dirname(os.path.abspath(__file__))
os.makedirs(OUT, exist_ok=True)

N_LANDLORDS = 12
N_TENANTS = 120
N_PROPERTIES = 24

CITIES = {
    "Tempe": (["85281", "85282", "85283"], 1.10),
    "Mesa": (["85201", "85203", "85210"], 0.92),
    "Phoenix": (["85004", "85006", "85008"], 1.00),
    "Scottsdale": (["85251", "85257"], 1.25),
    "Chandler": (["85224", "85225"], 1.00),
}
CITY_WEIGHTS = {"Tempe": 10, "Mesa": 4, "Phoenix": 4, "Scottsdale": 3, "Chandler": 3}
STREETS = {
    "Tempe": ["E Apache Blvd", "S Mill Ave", "E University Dr", "S Rural Rd", "E Lemon St",
              "S McClintock Dr", "E Broadway Rd", "S Dorsey Ln", "E Southern Ave", "S Hardy Dr"],
    "Mesa": ["W Main St", "N Dobson Rd", "W University Dr", "S Alma School Rd"],
    "Phoenix": ["N 7th St", "E McDowell Rd", "N Central Ave", "E Roosevelt St"],
    "Scottsdale": ["N Scottsdale Rd", "E Camelback Rd", "N Miller Rd", "E Thomas Rd"],
    "Chandler": ["W Chandler Blvd", "N Arizona Ave", "W Ray Rd", "S Dobson Rd"],
}
UNIVERSITIES = [("Arizona State University", 80), ("Grand Canyon University", 7),
                ("Mesa Community College", 6), ("Scottsdale Community College", 4),
                ("University of Arizona", 3)]
BASE_RENT = {0: 950, 1: 1150, 2: 1550, 3: 2000, 4: 2500}
BATHS = {0: 1.0, 1: 1.0, 2: 2.0, 3: 2.0, 4: 3.0}
SQFT = {0: (420, 520), 1: (600, 780), 2: (850, 1100), 3: (1150, 1500), 4: (1600, 2100)}

REQUESTS = {
    "plumbing": [("Kitchen sink is leaking under the cabinet", "medium"),
                 ("Toilet keeps running after flushing", "low"),
                 ("Bathroom drain is clogged and water is backing up", "medium"),
                 ("Water heater stopped working, no hot water", "high"),
                 ("Pipe burst under the bathroom sink and water is flooding the floor", "emergency")],
    "electrical": [("Outlet in the bedroom stopped working", "low"),
                   ("Lights flicker in the living room", "medium"),
                   ("Breaker keeps tripping when the microwave runs", "medium"),
                   ("Burning smell coming from a wall outlet", "emergency")],
    "appliance": [("Dishwasher does not drain", "low"),
                  ("Refrigerator is not cooling", "high"),
                  ("Washer leaks water during the spin cycle", "medium"),
                  ("Oven does not heat up", "medium")],
    "hvac": [("AC is blowing warm air", "high"),
             ("AC stopped working completely, apartment is over 90 degrees", "emergency"),
             ("Thermostat screen is blank", "medium"),
             ("Air filter needs replacing, vents are dusty", "low")],
    "pest": [("Seeing cockroaches in the kitchen", "medium"),
             ("Ants coming in through the patio door", "low"),
             ("Scorpion found in the bathroom", "high")],
    "structural": [("Front door lock is broken and the door won't close", "high"),
                   ("Window in the bedroom is cracked", "medium"),
                   ("Ceiling has a water stain that is growing", "medium")],
    "other": [("Parking gate remote stopped working", "low"),
              ("Mailbox key is missing", "low"),
              ("Smoke detector keeps chirping", "medium")],
}
CATEGORY_WEIGHTS = {"plumbing": 25, "electrical": 12, "appliance": 20, "hvac": 20,
                    "pest": 10, "structural": 8, "other": 5}
COST = {"plumbing": (80, 450), "electrical": (90, 400), "appliance": (60, 600), "hvac": (120, 900),
        "pest": (75, 250), "structural": (100, 700), "other": (20, 120)}
REVIEW_TEXT = {
    5: ["Great place, the landlord fixes things fast.", "Loved living here, close to campus and quiet.",
        "Best apartment I have rented near ASU."],
    4: ["Good location and fair rent. Parking is a bit tight.", "Nice unit, repairs took a few days but got done.",
        "Solid place overall, would rent again."],
    3: ["Okay for the price. Walls are thin.", "Average. AC struggled in the summer.",
        "Decent but maintenance was slow."],
    2: ["Too many pest problems and slow responses.", "Rent went up but nothing was improved."],
    1: ["Repairs were ignored for weeks. Would not recommend.", "Deposit was not returned without a clear reason."],
}

YEARS = [(date(2024, 8, 1), date(2025, 7, 31)),
         (date(2025, 8, 1), date(2026, 7, 31)),
         (date(2026, 8, 1), date(2027, 7, 31))]


def money(x, step=5):
    return round(x / step) * step


def wchoice(d):
    keys = list(d)
    return random.choices(keys, weights=[d[k] for k in keys])[0]


def rand_date(a, b):
    return a + timedelta(days=random.randint(0, (b - a).days))


people, tenants, landlords = [], [], []
emails = set()


def new_person():
    while True:
        first, last = fake.first_name(), fake.last_name()
        email = f"{first.lower()}.{last.lower()}{random.randint(1, 99)}@example.com"
        if email not in emails:
            emails.add(email)
            break
    pid = len(people) + 1
    phone = f"({random.choice(['480', '602', '623'])}) {random.randint(200, 999)}-{random.randint(1000, 9999)}"
    people.append([pid, f"{first} {last}", email, phone])
    return pid


for _ in range(N_LANDLORDS):
    pid = new_person()
    company = random.choice([f"{fake.last_name()} Property Management", f"{fake.last_name()} Rentals LLC",
                             f"Sun Devil {random.choice(['Housing', 'Living', 'Homes'])}", ""])
    landlords.append([pid, company])

for _ in range(N_TENANTS):
    pid = new_person()
    uni = random.choices([u for u, _ in UNIVERSITIES], weights=[w for _, w in UNIVERSITIES])[0]
    tenants.append([pid, uni])
tenant_ids = [t[0] for t in tenants]

properties, units = [], []
for prop_id in range(1, N_PROPERTIES + 1):
    city = wchoice(CITY_WEIGHTS)
    zips, factor = CITIES[city]
    ptype = random.choices(["apartment", "house", "townhouse", "condo"], weights=[50, 20, 18, 12])[0]
    address = f"{random.randint(100, 2999)} {random.choice(STREETS[city])}"
    landlord = landlords[(prop_id - 1) % N_LANDLORDS][0] if prop_id <= N_LANDLORDS else random.choice(landlords)[0]
    properties.append([prop_id, landlord, address, city, "AZ", random.choice(zips), ptype,
                       random.randint(1965, 2023)])

    if ptype == "house":
        unit_nos = ["A"]
    elif ptype == "townhouse":
        unit_nos = [str(i) for i in range(1, random.randint(2, 4) + 1)]
    else:
        unit_nos = [f"{floor}0{n}" for floor in range(1, random.randint(1, 2) + 1)
                    for n in range(1, random.randint(2, 4) + 1)]

    for no in unit_nos:
        if ptype == "house":
            beds = random.choice([3, 4])
        elif ptype == "townhouse":
            beds = random.choice([2, 3])
        else:
            beds = random.choices([0, 1, 2, 3], weights=[10, 35, 40, 15])[0]
        lo, hi = SQFT[beds]
        sqft = random.randint(lo, hi)
        rent = money(BASE_RENT[beds] * factor * random.uniform(0.9, 1.15))
        predicted = money(rent * random.uniform(0.86, 1.12))
        units.append([prop_id, no, beds, BATHS[beds], sqft, rent, "available", predicted])

leases, signs, requests, reviews = [], [], [], []
lived_at = {}
busy = {i: set() for i in range(len(YEARS))}
lease_id = 0
for u in units:
    prop_id, no, beds = u[0], u[1], u[2]
    for i, (start, end) in enumerate(YEARS):
        if random.random() > [0.55, 0.7, 0.72][i]:
            continue
        lease_id += 1
        rent = u[5] if i == 2 else money(u[5] * [0.92, 0.96][i])
        status = "ended" if end < TODAY else "active"
        leases.append([lease_id, prop_id, no, start, end, rent, money(rent * random.choice([0.5, 1.0]), 50), status])
        if status == "active":
            u[6] = "occupied"
        free = [t for t in tenant_ids if t not in busy[i]]
        signers = random.sample(free, k=max(1, min(beds, random.randint(1, 3))))
        for t in signers:
            busy[i].add(t)
            signs.append([t, lease_id])
            lived_at.setdefault(t, set()).add((prop_id, end))

        last_day = min(end, TODAY)
        for _ in range(random.choices([0, 1, 2, 3], weights=[30, 35, 25, 10])[0]):
            cat = wchoice(CATEGORY_WEIGHTS)
            desc, urgency = random.choice(REQUESTS[cat])
            submitted = rand_date(start, last_day)
            age = (TODAY - submitted).days
            if age > 30 or (age > 5 and random.random() < 0.6):
                rstatus = "resolved"
            else:
                rstatus = random.choice(["open", "in_progress"])
            resolved, cost = "", ""
            if rstatus == "resolved":
                days = {"emergency": (0, 1), "high": (1, 3), "medium": (2, 7), "low": (3, 14)}[urgency]
                resolved = min(submitted + timedelta(days=random.randint(*days)), TODAY)
                cost = money(random.uniform(*COST[cat]), 1)
            requests.append([len(requests) + 1, random.choice(signers), prop_id, no, desc, rstatus,
                             submitted, resolved, cost, cat, urgency])

    if u[6] == "available" and random.random() < 0.12:
        u[6] = "maintenance"

for t, stays in lived_at.items():
    for prop_id, end in sorted(stays):
        if random.random() < 0.35 and not any(r[0] == t and r[1] == prop_id for r in reviews):
            rating = random.choices([5, 4, 3, 2, 1], weights=[30, 35, 20, 10, 5])[0]
            if end > TODAY:
                rdate = rand_date(date(2026, 9, 15), TODAY - timedelta(days=2))
            else:
                rdate = min(end + timedelta(days=random.randint(-120, 45)), TODAY)
            reviews.append([t, prop_id, rating, random.choice(REVIEW_TEXT[rating]), rdate])


def write(name, header, rows):
    with open(os.path.join(OUT, name), "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(header)
        w.writerows(rows)
    print(f"{name}: {len(rows)} rows")


TEST_EMAILS = {1: "karl@example.com", 2: "danny@example.com", 3: "charles@example.com", 4: "william@example.com",
               13: "thomas@example.com", 14: "jared@example.com", 16: "amanda@example.com", 21: "elizabeth@example.com",
               57: "ricky@example.com"}
for pid, email in TEST_EMAILS.items():
    people[pid - 1][2] = email

OPEN_REQUESTS = {114, 116, 123}
for r in requests:
    if r[0] in OPEN_REQUESTS:
        r[5], r[7], r[8] = "open", "", ""

write("person.csv", ["person_id", "name", "email", "phone"], people)
write("tenant.csv", ["person_id", "university"], tenants)
write("landlord.csv", ["person_id", "company_name"], landlords)
write("property.csv", ["property_id", "landlord_id", "address", "city", "state", "zip", "type", "year_built"], properties)
write("unit.csv", ["property_id", "unit_no", "bedrooms", "bathrooms", "sqft", "rent", "status", "predicted_rent"], units)
write("lease.csv", ["lease_id", "property_id", "unit_no", "start_date", "end_date", "monthly_rent", "deposit", "status"], leases)
write("signs.csv", ["tenant_id", "lease_id"], signs)
write("maintenance_request.csv", ["request_id", "tenant_id", "property_id", "unit_no", "description", "status",
                                  "submitted_date", "resolved_date", "cost", "ai_category", "ai_urgency"], requests)
write("review.csv", ["tenant_id", "property_id", "rating", "comment", "review_date"], reviews)
