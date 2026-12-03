# The traffic loop from B2 ("while true; do curl -s -o /dev/null $APP/api/orders; sleep 0.1; done")
import time, urllib.request, urllib.error
while True:
    try:
        urllib.request.urlopen("http://127.0.0.1:8000/api/orders", timeout=5).read()
    except Exception:
        pass
    time.sleep(0.1)
