import re

CATEGORY_RULES = [
    ("electrical", {"outlet", "light", "lights", "breaker", "wiring", "switch", "sparks", "burning"}),
    ("appliance", {"dishwasher", "refrigerator", "fridge", "washer", "dryer", "oven", "stove", "microwave", "disposal"}),
    ("hvac", {"ac", "hvac", "thermostat", "filter", "vent", "vents", "furnace", "heating", "heat", "conditioner", "conditioning"}),
    ("pest", {"cockroach", "cockroaches", "roaches", "ants", "scorpion", "mice", "bugs", "pest", "pests", "roach", "mouse", "rats", "termites"}),
    ("plumbing", {"sink", "toilet", "drain", "pipe", "faucet", "leak", "leaking", "leaks", "heater", "shower", "flooding"}),
    ("structural", {"door", "lock", "window", "ceiling", "wall", "floor", "roof"}),
]

URGENCY_RULES = [
    ("emergency", {"burst", "flooding", "burning", "completely", "fire", "gas", "sparks"}),
    ("high", {"hot", "cooling", "warm", "scorpion", "lock"}),
    ("low", {"running", "outlet", "dishwasher", "filter", "ants", "remote", "mailbox"}),
]

BASE_RENT = {0: 950, 1: 1150, 2: 1550, 3: 2000, 4: 2500}
CITY_FACTOR = {"tempe": 1.10, "mesa": 0.92, "phoenix": 1.00, "scottsdale": 1.25, "chandler": 1.00}


def first_match(words, rules, default):
    for label, keywords in rules:
        if words & keywords:
            return label
    return default


def classify_request(description):
    words = set(re.findall(r"[a-z]+", description.lower()))
    return first_match(words, CATEGORY_RULES, "other"), first_match(words, URGENCY_RULES, "medium")


def predict_rent(city, bedrooms):
    base = BASE_RENT.get(bedrooms, 2500 + 500 * (bedrooms - 4))
    rent = base * CITY_FACTOR.get(city.strip().lower(), 1.00)
    return round(rent / 5) * 5
