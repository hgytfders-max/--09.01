import time, statistics, threading
from urllib import request
from concurrent.futures import ThreadPoolExecutor

URL = 'http://127.0.0.1:8080/'
times, errors, lock = [], 0, threading.Lock()

def hit(_):
    global errors
    t0 = time.perf_counter()
    try:
        with request.urlopen(URL, timeout=10) as r:
            r.read()
        with lock:
            times.append((time.perf_counter() - t0) * 1000)
    except Exception:
        with lock:
            errors += 1

start = time.perf_counter()
with ThreadPoolExecutor(max_workers=10) as ex:
    list(ex.map(hit, range(100)))
total = time.perf_counter() - start
times.sort()
print('Запросов: 100, одновременных подключений: 10')
print('Ошибок:', errors)
print('Всего времени: %.3f с' % total)
print('Запросов в секунду (RPS): %.1f' % (100 / total))
print('Среднее время отклика: %.1f мс' % statistics.mean(times))
print('Максимальное время: %.1f мс' % times[-1])