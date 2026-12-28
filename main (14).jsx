import React, { useState, useEffect } from 'react';
import { createRoot } from 'react-dom/client';

async function api(url, method = 'GET', body) {
  const headers = { 'Content-Type': 'application/json' };
  if (method !== 'GET') {
    const t = await (await fetch('/api/csrf')).json();
    headers[t.headerName] = t.token;
  }
  const r = await fetch('/api' + url, { method, headers, body: body && JSON.stringify(body) });
  if (!r.ok) throw new Error('الطلب مرفوض (' + r.status + ')');
  const text = await r.text();
  return text ? JSON.parse(text) : null;
}

const L = { username: 'اسم المستخدم', password: 'كلمة السر', CODE: 'رمز المادة', TITLE: 'اسم المادة', GRADE: 'العلامة', grade: 'العلامة', OFFERING_ID: 'رقم الشعبة', STATUS: 'الحالة', ENROLLMENT_ID: 'رقم التسجيل', enrollmentId: 'رقم التسجيل', FULL_NAME: 'اسم الطالب', reason: 'السبب', REQUEST_ID: 'رقم الطلب', EVENT_ID: 'رقم الحدث', OLD_GRADE: 'العلامة القديمة', NEW_GRADE: 'العلامة الجديدة', ACTOR_USER_ID: 'رقم المنفذ', EVENT_TIME: 'الوقت', REASON: 'السبب', ACTOR: 'المستخدم', OUTCOME: 'النتيجة' };
const R = { STUDENT: 'بوابة الطالب', LECTURER: 'بوابة المدرّس', REGISTRAR: 'دائرة القبول والتسجيل', AUDITOR: 'التدقيق الأمني' };

function Table({ rows }) {
  if (!rows.length) return <p>لا يوجد بيانات</p>;
  const keys = Object.keys(rows[0]);
  return <table><thead><tr>{keys.map(k => <th key={k}>{L[k] || k}</th>)}</tr></thead>
    <tbody>{rows.map((r, i) => <tr key={i}>{keys.map(k => <td key={k}>{r[k] ?? '-'}</td>)}</tr>)}</tbody></table>;
}

function Form({ title, fields, run }) {
  const [v, setV] = useState({});
  return <div className="card"><h3>{title}</h3>{fields.map(f => <input key={f} placeholder={L[f] || f} type={f === 'password' ? 'password' : 'text'} value={v[f] || ''} onChange={e => setV({ ...v, [f]: e.target.value })} />)}
    <button onClick={() => run(v)}>تنفيذ</button></div>;
}

function Logins() {
  const [rows, setRows] = useState([]);
  useEffect(() => { api('/auditor/logins').then(setRows).catch(() => {}); }, []);
  const count = o => rows.filter(r => r.OUTCOME === o).length;
  return <div className="card"><h3>سجل الدخول: ناجح {count('SUCCESS')} | فاشل {count('FAIL')}</h3><Table rows={rows} /></div>;
}

function App() {
  const [role, setRole] = useState(null);
  const [rows, setRows] = useState([]);
  const [msg, setMsg] = useState('');
  const list = { STUDENT: '/student/grades', LECTURER: '/lecturer/roster', AUDITOR: '/auditor/grades' }[role];
  const load = () => list && api(list).then(setRows).catch(e => setMsg(e.message));
  useEffect(() => { load(); }, [role]);
  const act = async (url, method, body) => {
    try { await api(url, method, body); setMsg('تم بنجاح'); load(); }
    catch (e) { setMsg(e.message); }
  };

  if (!role) return <>
        <Form title="تسجيل الدخول" fields={['username', 'password']} run={async v => {
      try { setRole((await api('/login', 'POST', v)).role); setMsg(''); }
      catch { setMsg('فشل تسجيل الدخول'); }
    }} />
    <p className="msg">{msg}</p>
  </>;

  return <>
    <div className="card"><h2>{R[role]}</h2>
    <button onClick={async () => { await api('/logout', 'POST'); setRole(null); setRows([]); setMsg(''); }}>تسجيل الخروج</button></div>
    <p className="msg">{msg}</p>
    {list && <div className="card"><Table rows={rows} /></div>}
    {role === 'AUDITOR' && <Logins />}
    {role === 'LECTURER' && <>
      <Form title="إدخال علامة" fields={['ENROLLMENT_ID', 'GRADE']} run={v => act('/lecturer/enrollments/' + v.ENROLLMENT_ID, 'PUT', { grade: v.GRADE })} />
      <Form title="تسليم الشعبة" fields={['OFFERING_ID']} run={v => act(`/lecturer/sections/${v.OFFERING_ID}/submit`, 'POST')} />
    </>}
    {role === 'REGISTRAR' && <>
      <Form title="نشر الشعبة" fields={['OFFERING_ID']} run={v => act(`/registrar/sections/${v.OFFERING_ID}/publish`, 'POST')} />
      <Form title="طلب تعديل" fields={['enrollmentId', 'grade', 'reason']} run={v => act('/registrar/changes', 'POST', v)} />
      <Form title="موافقة على طلب" fields={['REQUEST_ID']} run={v => act(`/registrar/changes/${v.REQUEST_ID}/approve`, 'POST')} />
    </>}
  </>;
}
createRoot(document.getElementById('root')).render(<><header><h1>جامعة آل البيت</h1><span>نظام السجلات الأكاديمية</span></header><main><App /></main></>);
