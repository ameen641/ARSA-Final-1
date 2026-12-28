# Deliberately vulnerable lab: localhost only, fake data only
import html, oracledb
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import urlparse, parse_qs

def search(q, fixed):
    with oracledb.connect(user='ars_lab', password='Lab123pw', dsn='db:1521/FREEPDB1') as c:
        cur = c.cursor()
        if fixed:
            cur.execute("SELECT name, secret FROM lab_students WHERE visible=1 AND name LIKE :q", q=f'%{q}%')
        else:
            cur.execute(f"SELECT name, secret FROM lab_students WHERE visible=1 AND name LIKE '%{q}%'")
        return cur.fetchall()

class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        url = urlparse(self.path)
        q = parse_qs(url.query).get('q', [''])[0]
        fixed = url.path == '/fixed'
        try:
            rows = ''.join(f'<li>{html.escape(n)} : {html.escape(s)}</li>' for n, s in search(q, fixed))
        except Exception as e:
            rows = 'Error' if fixed else html.escape(str(e))
        title = 'FIXED' if fixed else 'VULNERABLE'
        page = f'<meta charset="utf-8"><style>body{{margin:0;font-family:sans-serif;background:#f2f4f8}}header{{background:#8b1e1e;color:#fff;padding:18px}}main{{max-width:700px;margin:24px auto;background:#fff;padding:20px;border-radius:10px}}input{{padding:10px}}button{{padding:10px 20px}}</style><header><b>Al al-Bayt University</b> - SQL Injection Lab (fake data only)</header><main><h2>{title} search</h2><form><input name="q" value="{html.escape(q)}" size="40"><button>Search</button></form><ul>{rows}</ul><a href="/">vulnerable</a> | <a href="/fixed">fixed</a></main>'
        self.send_response(200)
        self.send_header('Content-Type', 'text/html; charset=utf-8')
        self.end_headers()
        self.wfile.write(page.encode())

ThreadingHTTPServer(('0.0.0.0', 8090), Handler).serve_forever()
