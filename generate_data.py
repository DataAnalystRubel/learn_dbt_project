"""
Generates intentionally DIRTY raw data for the learn_dbt_project (ecommerce / hr / sales).
Usage: python generate_data.py <project_dir>
Writes CSVs to <project_dir>/raw_data and mapping seeds to <project_dir>/seeds.
"""
import csv
import os
import random
import sys
from datetime import date, timedelta

random.seed(42)
PROJECT = sys.argv[1]
RAW = os.path.join(PROJECT, "raw_data")
SEEDS = os.path.join(PROJECT, "seeds")
os.makedirs(RAW, exist_ok=True)
os.makedirs(SEEDS, exist_ok=True)


# ---------------------------------------------------------------- helpers
def write_csv(folder, name, header, rows):
    with open(os.path.join(folder, name + ".csv"), "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(header)
        w.writerows(rows)
    print(f"{name:28s} {len(rows):>7,d} rows")


def fmt_date(d, dirty=0.35):
    """Mixed date formats -> parse_date macro must handle all four."""
    if d is None:
        return ""
    if random.random() > dirty:
        return d.strftime("%Y-%m-%d")
    return random.choice([d.strftime("%d/%m/%Y"), d.strftime("%m-%d-%Y"), d.strftime("%b %-d, %Y")])


def fmt_money(x, dirty=0.4):
    r = random.random()
    if r > dirty:
        return f"{x:.2f}"
    return random.choice([f"${x:,.2f}", f"{x:,.2f}", f"{x:.2f} USD", f"USD {x:,.2f}"])


def messy_case(s):
    r = random.random()
    if r < 0.12:
        return s.upper()
    if r < 0.24:
        return s.lower()
    if r < 0.32:
        return "  " + s + " "
    return s


def maybe_null(v, p, tokens=("", "NULL", "N/A")):
    return random.choice(tokens) if random.random() < p else v


def rand_date(start, end):
    return start + timedelta(days=random.randint(0, (end - start).days))


def write_mapping_seed(name, mapping):
    """mapping: {standard: [variants...]} -> seeds/<name>.csv (raw_value lower/trimmed)."""
    rows, seen = [], set()
    for std, variants in mapping.items():
        for v in variants + [std]:
            k = v.strip().lower()
            if k not in seen:
                seen.add(k)
                rows.append([k, std])
    write_csv(SEEDS, name, ["raw_value", "standard_value"], rows)


def pick_variant(mapping, std):
    return random.choice(mapping[std] + [std])


# ---------------------------------------------------------------- mappings
COUNTRY = {
    "United States": ["USA", "usa", "US", "U.S.", "united states", "U.S.A"],
    "United Kingdom": ["UK", "uk", "U.K.", "Great Britain", "united kingdom"],
    "Canada": ["CA", "canada", "CANADA"],
    "Germany": ["DE", "germany", "Deutschland"],
    "India": ["IN", "india", "INDIA"],
    "Australia": ["AU", "australia"],
    "Bangladesh": ["BD", "bangladesh"],
    "United Arab Emirates": ["UAE", "uae", "U.A.E"],
}
ORDER_STATUS = {
    "Completed": ["completed", "COMPLETE", "Complete", "delivered", "Delivered"],
    "Shipped": ["shipped", "SHIPPED", "in transit"],
    "Processing": ["processing", "PROCESSING", "Pending Shipment"],
    "Cancelled": ["canceled", "Canceled", "CANCELLED", "cancelled"],
    "Returned": ["returned", "RETURNED", "Return"],
}
CATEGORY = {
    "Electronics": ["electronics", "ELECTRONICS", "Electronic", "Elec"],
    "Home & Kitchen": ["Home and Kitchen", "home&kitchen", "HOME & KITCHEN", "Home Kitchen"],
    "Clothing": ["clothing", "Clothes", "Apparel", "CLOTHING"],
    "Sports & Outdoors": ["Sports and Outdoors", "sports", "Sports & Outdoor"],
    "Beauty": ["beauty", "BEAUTY", "Beauty & Care"],
    "Books": ["books", "BOOKS", "Book"],
    "Toys": ["toys", "TOYS", "Toy", "Toys & Games"],
}
PAY_METHOD = {
    "Credit Card": ["credit card", "CC", "Credit_Card", "credit-card", "CREDIT CARD"],
    "PayPal": ["paypal", "PAYPAL", "Pay Pal"],
    "Debit Card": ["debit card", "DC", "Debit_Card"],
    "Cash on Delivery": ["COD", "cod", "cash on delivery"],
    "Bank Transfer": ["bank transfer", "wire", "Wire Transfer", "BANK_TRANSFER"],
}
PAY_STATUS = {
    "Paid": ["paid", "PAID", "Success"],
    "Failed": ["failed", "Declined"],
    "Refunded": ["refunded", "REFUNDED"],
    "Pending": ["pending", "PENDING"],
}
REGION = {
    "North America": ["NA", "north america", "N. America", "NORTH AMERICA"],
    "EMEA": ["emea", "Europe, Middle East & Africa", "Europe"],
    "APAC": ["apac", "Asia Pacific", "ASIA-PACIFIC"],
    "LATAM": ["latam", "Latin America", "LATIN AMERICA"],
}
CHANNEL = {
    "Online": ["online", "ONLINE", "web", "Web Store"],
    "Retail": ["retail", "Retail Store", "RETAIL", "store"],
    "Partner": ["partner", "PARTNER", "Reseller"],
}

write_mapping_seed("country_mapping", COUNTRY)
write_mapping_seed("order_status_mapping", ORDER_STATUS)
write_mapping_seed("category_mapping", CATEGORY)
write_mapping_seed("payment_method_mapping", PAY_METHOD)
write_mapping_seed("region_mapping", REGION)
write_mapping_seed("channel_mapping", CHANNEL)

FIRST = ["James", "Mary", "John", "Patricia", "Robert", "Jennifer", "Michael", "Linda", "William", "Elizabeth",
         "David", "Barbara", "Richard", "Susan", "Joseph", "Jessica", "Thomas", "Sarah", "Charles", "Karen",
         "Rahim", "Fatima", "Arjun", "Priya", "Omar", "Aisha", "Liam", "Emma", "Noah", "Olivia", "Hans", "Sofia"]
LAST = ["Smith", "Johnson", "Williams", "Brown", "Jones", "Garcia", "Miller", "Davis", "Rodriguez", "Martinez",
        "Hossain", "Rahman", "Khan", "Patel", "Singh", "Ahmed", "Mueller", "Schmidt", "Wilson", "Anderson",
        "Taylor", "Thomas", "Moore", "Jackson", "Martin", "Lee", "Walker", "Hall", "Allen", "Young"]
DOMAINS = ["gmail.com", "yahoo.com", "outlook.com", "hotmail.com", "example.org"]
CITIES = ["New York", "London", "Toronto", "Berlin", "Mumbai", "Sydney", "Dhaka", "Dubai", "Chicago", "Austin"]


def dirty_email(first, last, n, domain_pool, null_p=0.04, bad_p=0.03):
    r = random.random()
    if r < null_p:
        return random.choice(["", "NULL", "n/a"])
    if r < null_p + bad_p:
        return random.choice([f"{first.lower()}.{last.lower()}{n}", f"{first.lower()}@", f"{first}{last}@@mail.com",
                              f"{first.lower()} {last.lower()}@gmail.com", "not provided"])
    e = f"{first.lower()}.{last.lower()}{n}@{random.choice(domain_pool)}"
    return messy_case(e) if random.random() < 0.25 else e


def dirty_phone():
    d = "".join(random.choice("0123456789") for _ in range(10))
    r = random.random()
    if r < 0.08:
        return random.choice(["", "N/A", "000", "unknown"])
    return random.choice([f"({d[:3]}) {d[3:6]}-{d[6:]}", f"{d[:3]}-{d[3:6]}-{d[6:]}", d, f"+1 {d[:3]} {d[3:6]} {d[6:]}"])


GENDER = ["M", "F", "Male", "Female", "male", "female", "m", "f", "", "NULL", "Other"]
BOOL = ["Y", "N", "1", "0", "true", "false", "Yes", "No", "TRUE", "FALSE"]

# ================================================================ ECOMMERCE
# ---- customers
customers = []
for i in range(1, 5001):
    f, l = random.choice(FIRST), random.choice(LAST)
    customers.append([
        f"C{i:05d}", messy_case(f), messy_case(l), dirty_email(f, l, i, DOMAINS), dirty_phone(),
        maybe_null(pick_variant(COUNTRY, random.choice(list(COUNTRY))), 0.03),
        maybe_null(random.choice(CITIES), 0.05, ("", "NULL")),
        fmt_date(rand_date(date(2020, 1, 1), date(2024, 6, 30))),
        random.choice(GENDER), random.choice(BOOL),
    ])
cust_ids = [c[0] for c in customers]
# duplicate customer records (same id, re-keyed attributes) ~3%
for c in random.sample(customers, 150):
    dup = c.copy()
    dup[3] = dup[3].upper() if dup[3] else dup[3]
    dup[7] = fmt_date(rand_date(date(2020, 1, 1), date(2024, 6, 30)), 1.0)
    customers.append(dup)
random.shuffle(customers)
write_csv(RAW, "ecommerce_customers",
          ["customer_id", "first_name", "last_name", "email", "phone", "country", "city", "signup_date", "gender", "is_active"],
          customers)

# ---- products
products, price_of = [], {}
BRANDS = ["Acme", "Globex", "Initech", "Umbrella", "Hooli", "Stark", "Wayne", "Wonka", "Soylent", "Vandelay"]
for i in range(1, 301):
    cat = random.choice(list(CATEGORY))
    price = round(random.uniform(5, 900), 2)
    price_of[f"P{i:04d}"] = price
    cost = round(price * random.uniform(0.4, 0.8), 2)
    if random.random() < 0.02:
        cost = round(price * 1.4, 2)  # cost > price
    shown = price
    r = random.random()
    if r < 0.02:
        shown = -price
    elif r < 0.03:
        shown = 0
    stock = str(random.randint(0, 500))
    if random.random() < 0.03:
        stock = random.choice(["-5", "", "NULL", "many"])
    products.append([
        f"P{i:04d}", messy_case(f"{random.choice(BRANDS)} {cat.split()[0]} Item {i}"),
        pick_variant(CATEGORY, cat) if random.random() < 0.45 else cat,
        maybe_null(random.choice(BRANDS).lower() if random.random() < 0.3 else random.choice(BRANDS), 0.04, ("", "NULL")),
        maybe_null(fmt_money(shown), 0.02), fmt_money(cost, 0.2), stock,
        fmt_date(rand_date(date(2019, 1, 1), date(2024, 1, 1))),
    ])
for p in random.sample(products, 8):
    products.append(p.copy())  # exact duplicates
random.shuffle(products)
write_csv(RAW, "ecommerce_products",
          ["product_id", "product_name", "category", "brand", "unit_price", "cost_price", "stock_qty", "created_at"], products)
prod_ids = list(price_of)

# ---- orders / order_items / payments
orders, items, payments = [], [], []
item_seq = pay_seq = 0
QTY_WORDS = {1: "one", 2: "two", 3: "three"}
for o in range(1, 20001):
    oid = f"ORD-{o:06d}"
    odate = rand_date(date(2022, 1, 1), date(2024, 12, 31))
    disc = random.choice([0, 0, 0, 5, 10, 15, 20])
    gross = 0.0
    for _ in range(random.randint(1, 5)):
        item_seq += 1
        pid = random.choice(prod_ids)
        qty = random.randint(1, 6)
        price = price_of[pid]
        line = round(qty * price, 2)
        gross += line
        qshow = str(qty)
        r = random.random()
        if r < 0.01:
            qshow = str(-qty)
        elif r < 0.02:
            qshow = "0"
        elif r < 0.025 and qty in QTY_WORDS:
            qshow = QTY_WORDS[qty]
        lshow = line if random.random() > 0.02 else round(line * random.uniform(0.5, 1.5), 2)
        row = [f"OI-{item_seq:07d}", oid, pid if random.random() > 0.015 else f"P{random.randint(900, 999)}",
               qshow, fmt_money(price), fmt_money(lshow)]
        items.append(row)
        if random.random() < 0.01:
            items.append(row.copy())  # duplicate item rows
    net = round(gross * (1 - disc / 100), 2)
    cust = random.choice(cust_ids)
    r = random.random()
    cust = "C" + str(random.randint(90000, 99999)) if r < 0.02 else ("" if r < 0.03 else cust)
    st = random.choices(list(ORDER_STATUS), weights=[60, 15, 8, 10, 7])[0]
    shown_total = net if random.random() > 0.03 else round(net * random.uniform(0.8, 1.2), 2)
    od = odate if random.random() > 0.005 else date(2030, random.randint(1, 12), random.randint(1, 28))
    orders.append([
        oid, cust, fmt_date(od), pick_variant(ORDER_STATUS, st) if random.random() < 0.5 else st,
        maybe_null(pick_variant(COUNTRY, random.choice(list(COUNTRY))), 0.04),
        maybe_null(fmt_money(shown_total), 0.01),
        random.choice([f"{disc}%", str(disc), str(disc)]) if disc else random.choice(["0", "", "0%", "NULL"]),
    ])
    # payments: ~5% completed orders have none, ~8% have two partial payments
    if random.random() < 0.05:
        continue
    splits = [1.0] if random.random() > 0.08 else [0.5, 0.5]
    for s in splits:
        pay_seq += 1
        pstat = "Paid" if st in ("Completed", "Shipped") else random.choice(["Paid", "Pending", "Failed", "Refunded"])
        if st == "Returned":
            pstat = "Refunded"
        payments.append([
            f"PAY-{pay_seq:07d}", oid, pick_variant(PAY_METHOD, random.choice(list(PAY_METHOD))) if random.random() < 0.5
            else random.choice(list(PAY_METHOD)),
            fmt_date(odate + timedelta(days=random.randint(0, 3))),
            fmt_money(round(net * s, 2)), pick_variant(PAY_STATUS, pstat) if random.random() < 0.5 else pstat,
        ])
random.shuffle(orders)
random.shuffle(items)
random.shuffle(payments)
write_csv(RAW, "ecommerce_orders",
          ["order_id", "customer_id", "order_date", "order_status", "shipping_country", "total_amount", "discount_pct"], orders)
write_csv(RAW, "ecommerce_order_items",
          ["order_item_id", "order_id", "product_id", "quantity", "unit_price", "line_total"], items)
write_csv(RAW, "ecommerce_payments",
          ["payment_id", "order_id", "payment_method", "payment_date", "amount", "payment_status"], payments)

# ================================================================ HR
DEPTS = [("D01", "Finance", "New York"), ("D02", "Human Resources", "London"), ("D03", "Information Technology", "Dhaka"),
         ("D04", "Sales", "Chicago"), ("D05", "Marketing", "Berlin"), ("D06", "Operations", "Toronto"),
         ("D07", "Customer Support", "Mumbai"), ("D08", "Legal", "London"), ("D09", "Procurement", "Dubai"),
         ("D10", "Research & Development", "Sydney"), ("D11", "Data & Analytics", "Dhaka"), ("D12", "Logistics", "Austin")]
TITLES = {
    "Data Analyst": ["Data Analyst", "data analyst", "DATA ANALYST"],
    "Senior Data Analyst": ["Sr. Data Analyst", "Senior Data Analyst", "senior data analyst", "SR DATA ANALYST"],
    "Junior Accountant": ["Jr. Accountant", "Junior Accountant", "junior accountant"],
    "Sales Executive": ["Sales Executive", "sales executive", "Sales Exec."],
    "HR Manager": ["HR Manager", "hr manager", "Human Resources Manager"],
    "Software Engineer": ["Software Engineer", "software engineer", "SW Engineer"],
    "Marketing Specialist": ["Marketing Specialist", "marketing specialist"],
    "Operations Manager": ["Operations Manager", "ops manager", "OPERATIONS MANAGER"],
}
write_mapping_seed("job_title_mapping", TITLES)
EMP_STATUS = {
    "Active": ["Active", "active", "ACTIVE", "Active "],
    "Terminated": ["terminated", "Terminated", "Fired"],
    "Resigned": ["resigned", "Resigned", "Resign"],
    "On Leave": ["On Leave", "on-leave", "on leave"],
}
employees = []
for i in range(1, 801):
    eid = f"E{i:04d}"
    f, l = random.choice(FIRST), random.choice(LAST)
    hire = rand_date(date(2015, 1, 1), date(2024, 10, 1))
    dept = random.choice(DEPTS)[0]
    r = random.random()
    dept = "D99" if r < 0.02 else ("" if r < 0.035 else dept)
    base = random.choice(list(TITLES))
    salary = float(random.randrange(35000, 160000, 500))
    r = random.random()
    sal_show = -salary if r < 0.01 else (0 if r < 0.02 else salary)
    sal_txt = random.choice([f"{sal_show:.0f}", f"${sal_show:,.0f}", f"{sal_show:,.2f}", f"{sal_show:.2f} USD"])
    status = random.choices(list(EMP_STATUS), weights=[78, 8, 10, 4])[0]
    term = ""
    if status in ("Terminated", "Resigned"):
        t = hire + timedelta(days=random.randint(60, 2000))
        t = min(t, date(2024, 12, 31))
        if random.random() < 0.05:
            t = hire - timedelta(days=random.randint(1, 100))  # termination before hire
        term = fmt_date(t)
    birth = rand_date(date(1964, 1, 1), date(2002, 12, 31))
    r = random.random()
    if r < 0.01:
        birth = date(1900, 1, 1)
    elif r < 0.015:
        birth = date(2031, 5, 5)
    mgr = f"E{random.randint(1, 40):04d}" if i > 40 else ""
    if mgr and random.random() < 0.01:
        mgr = eid  # self-managed
    if mgr and random.random() < 0.01:
        mgr = "E9999"  # orphan manager
    employees.append([
        eid, messy_case(f), messy_case(l),
        dirty_email(f, l, i, ["acme-corp.com"], 0.03, 0.02), fmt_date(hire), dept,
        random.choice(TITLES[base]), sal_txt, mgr, pick_variant(EMP_STATUS, status), term,
        fmt_date(birth), random.choice(GENDER),
    ])
for e in random.sample(employees, 15):
    employees.append(e.copy())
random.shuffle(employees)
write_csv(RAW, "hr_employees",
          ["employee_id", "first_name", "last_name", "email", "hire_date", "department_id", "job_title", "salary",
           "manager_id", "employment_status", "termination_date", "birth_date", "gender"], employees)

departments = []
for did, name, loc in DEPTS:
    departments.append([did, messy_case(name), maybe_null(loc, 0.1, ("", "NULL")),
                        maybe_null(f"E{random.randint(1, 40):04d}", 0.15, ("", "NULL")),
                        random.choice([f"{random.randint(200, 900) * 1000:,}", f"{random.randint(200, 900) * 1000}", f"${random.randint(200, 900) * 1000:,}"])])
departments.append(departments[2].copy())  # duplicate IT row
write_csv(RAW, "hr_departments", ["department_id", "department_name", "location", "manager_id", "annual_budget"], departments)

attendance = []
emp_ids = [e[0] for e in employees]
att_seq = 0


def fmt_time(h, m):
    return random.choice([f"{h:02d}:{m:02d}", f"{h:02d}:{m:02d}", f"{(h - 1) % 12 + 1}:{m:02d} {'AM' if h < 12 else 'PM'}"])


while len(attendance) < 25000:
    att_seq += 1
    emp = random.choice(emp_ids)
    d = rand_date(date(2024, 1, 1), date(2024, 12, 31))
    if d.weekday() >= 5:
        continue
    st = random.choices(["P", "A", "L", "WFH"], weights=[70, 6, 8, 16])[0]
    st_show = {"P": random.choice(["P", "Present", "present"]), "A": random.choice(["A", "Absent", "absent"]),
               "L": random.choice(["L", "Leave"]), "WFH": random.choice(["WFH", "Remote"])}[st]
    cin = cout = ""
    if st in ("P", "WFH"):
        ih, im = random.randint(7, 10), random.randint(0, 59)
        oh, om = random.randint(16, 19), random.randint(0, 59)
        cin, cout = fmt_time(ih, im), fmt_time(oh, om)
        if random.random() < 0.02:
            cin, cout = cout, cin  # swapped times
        if random.random() < 0.03:
            cout = random.choice(["", "NULL"])  # forgot to clock out
    attendance.append([f"ATT-{att_seq:07d}", emp, fmt_date(d, 0.2), cin, cout, st_show])
for a in random.sample(attendance, 300):
    dup = a.copy()
    dup[0] = a[0] + "-DUP"
    attendance.append(dup)  # same employee/day, different id
random.shuffle(attendance)
write_csv(RAW, "hr_attendance", ["attendance_id", "employee_id", "work_date", "check_in", "check_out", "status"], attendance)

# ================================================================ SALES
reps = []
for i in range(1, 61):
    f, l = random.choice(FIRST), random.choice(LAST)
    reg = random.choice(list(REGION))
    reps.append([f"R{i:03d}", f"  {f.lower()}   {l.upper()} " if random.random() < 0.2 else f"{f} {l}",
                 pick_variant(REGION, reg) if random.random() < 0.5 else reg,
                 dirty_email(f, l, i, ["acme-corp.com"], 0.05, 0.03), fmt_date(rand_date(date(2016, 1, 1), date(2023, 12, 31))),
                 maybe_null(f"{random.choice(FIRST)} {random.choice(LAST)}", 0.1, ("", "NULL"))])
reps.append(reps[5].copy())
write_csv(RAW, "sales_reps", ["rep_id", "rep_name", "region", "email", "hire_date", "manager_name"], reps)
rep_ids = [r[0] for r in reps]

txns = []
for t in range(1, 30001):
    pid = random.choice(prod_ids)
    qty = random.randint(1, 20)
    disc = random.choice([0, 0, 5, 10, 15, 25])
    price = price_of[pid]
    amount = round(qty * price * (1 - disc / 100), 2)
    rep = random.choice(rep_ids)
    r = random.random()
    rep = "R" + str(random.randint(200, 299)) if r < 0.02 else ("" if r < 0.03 else rep)
    qshow = str(qty) if random.random() > 0.01 else str(-qty)
    ashow = amount if random.random() > 0.03 else round(amount * random.uniform(0.7, 1.3), 2)
    ch = random.choice(list(CHANNEL))
    txns.append([f"T{t:06d}", rep, random.choice(cust_ids), pid, fmt_date(rand_date(date(2022, 1, 1), date(2024, 12, 31))),
                 qshow, fmt_money(price), f"{disc}%" if random.random() < 0.5 else str(disc), fmt_money(ashow),
                 pick_variant(CHANNEL, ch) if random.random() < 0.5 else ch,
                 random.choice(["USD", "usd", "$", "US Dollar", "USD"])])
for x in random.sample(txns, 200):
    txns.append(x.copy())
random.shuffle(txns)
write_csv(RAW, "sales_transactions",
          ["txn_id", "rep_id", "customer_id", "product_id", "txn_date", "quantity", "unit_price", "discount_pct", "amount",
           "channel", "currency"], txns)

targets = []
for rid in rep_ids:
    for y in (2022, 2023, 2024):
        for q in (1, 2, 3, 4):
            targets.append([rid, str(y), random.choice([f"Q{q}", f"q{q}", str(q), f"Quarter {q}"]),
                            fmt_money(round(random.uniform(40000, 250000), 0))])
for x in random.sample(targets, 10):
    targets.append(x.copy())
write_csv(RAW, "sales_targets", ["rep_id", "year", "quarter", "target_amount"], targets)
