#!/usr/bin/env python3
"""server.py — демо-стенд (Flask + SQLite), зеркало submit.php. Запуск: python server.py"""
import re, sqlite3, os
from flask import Flask, request, jsonify, send_from_directory
BASE = os.path.dirname(os.path.abspath(__file__))
PUB = os.path.join(BASE, 'public'); DB = os.path.join(BASE, 'demo.sqlite3')
app = Flask(__name__, static_folder=PUB, static_url_path='')
SCHEMA = """
CREATE TABLE IF NOT EXISTS users(id INTEGER PRIMARY KEY, name TEXT, email TEXT UNIQUE, phone TEXT,
  password_hash TEXT, role TEXT CHECK(role IN ('admin','manager','tutor','parent')) DEFAULT 'parent',
  created_at TEXT DEFAULT CURRENT_TIMESTAMP);
CREATE TABLE IF NOT EXISTS locations(id INTEGER PRIMARY KEY, address TEXT, school TEXT);
CREATE TABLE IF NOT EXISTS services(id INTEGER PRIMARY KEY, title TEXT, slug TEXT UNIQUE, category TEXT,
  description TEXT, age_min INTEGER DEFAULT 6, age_max INTEGER DEFAULT 14, price REAL DEFAULT 0,
  unit TEXT DEFAULT 'месяц', is_active INTEGER DEFAULT 1);
CREATE TABLE IF NOT EXISTS requests(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, phone TEXT NOT NULL,
  email TEXT, child_age INTEGER, comment TEXT, service_id INTEGER NOT NULL REFERENCES services(id),
  location_id INTEGER REFERENCES locations(id), status TEXT DEFAULT 'new',
  manager_id INTEGER REFERENCES users(id), created_at TEXT DEFAULT CURRENT_TIMESTAMP);
CREATE TABLE IF NOT EXISTS promotions(id INTEGER PRIMARY KEY, title TEXT, description TEXT,
  discount_percent INTEGER DEFAULT 0, date_start TEXT, date_end TEXT, service_id INTEGER REFERENCES services(id));
CREATE TABLE IF NOT EXISTS reviews(id INTEGER PRIMARY KEY, author TEXT, child_age INTEGER,
  rating INTEGER CHECK(rating BETWEEN 1 AND 5) DEFAULT 5, body TEXT, service_id INTEGER REFERENCES services(id),
  is_approved INTEGER DEFAULT 0, created_at TEXT DEFAULT CURRENT_TIMESTAMP);
"""
def db():
    con = sqlite3.connect(DB); con.execute('PRAGMA foreign_keys=ON'); return con
def init():
    con = db(); con.executescript(SCHEMA)
    if con.execute('SELECT COUNT(*) FROM services').fetchone()[0] == 0:
        con.executemany('INSERT INTO services(id,title,slug,category,price,unit) VALUES(?,?,?,?,?,?)', [
            (1,'ИТ-навыки весь год (абонемент на месяц)','it-navyki-god','course',6300,'месяц (4 занятия по 2 ч)'),
            (2,'Бесплатное пробное занятие','probnoe-zanyatie','trial',0,'занятие 60 мин'),
            (3,'Летние КИБЕРканикулы','letnie-kiberkanikuly','camp',13500,'смена 5 дней'),
            (4,'Осенние КИБЕРканикулы','osennie-kiberkanikuly','camp',12500,'смена 5 дней'),
            (5,'Подарочный сертификат на месяц обучения','podarochnyy-sertifikat','certificate',6300,'номинал')])
        con.executemany('INSERT INTO locations(id,address,school) VALUES(?,?,?)', [
            (1,'ул. Изумрудная, 27','СОШ №32'),(2,'ул. Луначарского, 40','СОШ №26'),
            (3,'Московский тракт, 22, к. 1','СОШ №30'),(4,'пр-д Солнечный, 24','СОШ №94, корпус 1'),
            (5,'пр-д Геологоразведчиков, 14','Лицей №93, корпус 2'),(6,'ул. Василия Гольцова, 10','2-й этаж'),
            (7,'ул. Пермякова, 39а','СОШ №27, корпус 1')])
        con.executemany('INSERT INTO users(id,name,email,role) VALUES(?,?,?,?)', [
            (1,'Администратор сайта','admin@kiberone-tyumen.local','admin'),
            (2,'Ольга, менеджер филиала','tyumen@kiber-one.com','manager'),
            (3,'Андрей Студенский','studenskiy@kiberone-tyumen.local','tutor'),
            (4,'Георгис Михаилидис','mihailidis@kiberone-tyumen.local','tutor'),
            (5,'Елена (родитель)','elena.parent@example.com','parent')])
    con.commit(); con.close()
@app.get('/')
def index(): return send_from_directory(PUB, 'index.html')
@app.get('/api/requests.count')
def count():
    con = db(); n = con.execute('SELECT COUNT(*) FROM requests').fetchone()[0]; con.close()
    return jsonify(count=n)
@app.post('/submit')
def submit():
    f = request.form
    if (f.get('website') or '').strip(): return jsonify(ok=False, error='Заявка отклонена'), 422
    name = (f.get('name') or '').strip()
    if not (2 <= len(name) <= 100): return jsonify(ok=False, error='Укажите имя (2–100 символов)'), 422
    d = re.sub(r'\D', '', f.get('phone') or '')
    if len(d) == 11 and d[0] == '8': d = '7' + d[1:]
    if len(d) != 11 or d[0] != '7': return jsonify(ok=False, error='Телефон в формате +7 (XXX) XXX-XX-XX'), 422
    phone = f'+7 ({d[1:4]}) {d[4:7]}-{d[7:9]}-{d[9:11]}'
    if f.get('consent') != 'on': return jsonify(ok=False, error='Необходимо согласие на обработку персональных данных'), 422
    age = f.get('child_age') or None
    if age is not None:
        age = int(age)
        if not (6 <= age <= 14): return jsonify(ok=False, error='Возраст ребёнка: от 6 до 14 лет'), 422
    comment = (f.get('comment') or '').strip()[:500] or None
    try: service = int(f.get('service_id') or 0)
    except ValueError: return jsonify(ok=False, error='Выберите услугу из списка'), 422
    loc = f.get('location_id') or None
    if loc is not None: loc = int(loc)
    con = db()
    if not con.execute('SELECT id FROM services WHERE id=? AND is_active=1', (service,)).fetchone():
        con.close(); return jsonify(ok=False, error='Выберите услугу из списка'), 422
    if loc is not None and not con.execute('SELECT id FROM locations WHERE id=?', (loc,)).fetchone():
        con.close(); return jsonify(ok=False, error='Выберите локацию из списка'), 422
    cur = con.execute('INSERT INTO requests(name,phone,email,child_age,comment,service_id,location_id,status) '
                      'VALUES(?,?,?,?,?,?,?,?)', (name, phone, None, age, comment, service, loc, 'new'))
    con.commit(); rid = cur.lastrowid; con.close()
    return jsonify(ok=True, id=rid)
if __name__ == '__main__':
    init(); app.run(host='127.0.0.1', port=8080, threaded=True)
