import json,random, uuid, time,datetime

landing = "/Volumes/enterprise/bronze/landing/card_transactions"
dbutils.fs.mkdirs(landing)

merchants =[("Woolworths","5411"),("Coles","5411"),("Uber","4121"),("Quantas","3000"),("Netflix","4899"),("Bunnings","5200"),("Shell","5541"),("Cafe Nero","5814")]
channels = ["POS","ONLINE","ATM","MOBILE"]
accounts = [f"ACC{n:06d}" for n in range(1,301)]

def make_txn():
    m, mcc = random.choice(merchants)
    return {
        "txn_id":str(uuid.uuid4()),
        "account_id" : random.choice(accounts),
        "merchant":m,
        "mcc":mcc,
        "amount":round(random.uniform(2,900),2),
        "currency":random.choices(["AUD","USD","EUR"],[90,7,3])[0],
        "channel":random.choice(channels),
        "status":random.choices(["APPROVED","DECLINED"],[95,5])[0],
        "event_time":datetime.datetime.now(datetime.timezone.utc).isoformat()
    }

def corrupt(t):
    kind = random.choice(["neg","null_acc","bad_ccy"])
    if kind == "neg":t["amount"] = -abs(t["amount"])
    elif kind == "null_acc":t["account_id"] = None
    else: t["currency"] = "XXX"
    return t

def write_batch(n=200):
    txns =[]
    for _ in range(n):
        t=make_txn()
        if random.random()<0.03: t=corrupt(t)
        txns.append(t)
        if random.random() <0.02 : txns.append(dict(t))  #duplicate
    base = int(time.time()*1000)
    path = f"{landing}/batch_{base}.json"
    with open(path, "w") as f:
        for i, t in enumerate(txns):
            f.write(json.dumps({
                "topic": "card_transactions",
                "partition": random.randint(0, 2),
                "offset": base + i,
                "key": t["account_id"],
                "value": json.dumps(t),
                "timestamp": t["event_time"],
            }) + "\n")  

for _ in range(3):
    write_batch()
    time.sleep(1)

print(dbutils.fs.ls(landing))
