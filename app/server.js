// server.js — produktionsklar Express-app
app.use(bodyParser.urlencoded({ extended: true }));


// Serve static files
app.use(express.static(path.join(__dirname, 'public')));


// SQL: hämtas från env
const dbConn = process.env.DB_CONN;
if (!dbConn) {
console.error('DB_CONN saknas. Stoppar.');
process.exit(1);
}


const sqlConfig = {
connectionString: dbConn
};


// Enkel pool
let pool;
async function initDb(){
try{
pool = await sql.connect(sqlConfig);
console.log('Connected to Azure SQL');
}catch(err){
console.error('DB connection failed', err);
process.exit(1);
}
}


// API endpoint för registrering
app.post('/api/register', async (req, res) => {
try{
const { name, email, phone, company, title, role } = req.body;
// Grundläggande validering
if(!name || !email || !company || !title) return res.status(400).json({ error: 'Missing required fields' });


const ts = new Date().toISOString();
const query = `INSERT INTO registrations (name, email, phone, company, title, role, createdAt) OUTPUT INSERTED.id VALUES (@name,@email,@phone,@company,@title,@role,@createdAt)`;
const request = pool.request();
request.input('name', sql.NVarChar(200), name);
request.input('email', sql.NVarChar(200), email);
request.input('phone', sql.NVarChar(50), phone);
request.input('company', sql.NVarChar(200), company);
request.input('title', sql.NVarChar(200), title);
request.input('role', sql.NVarChar(50), role);
request.input('createdAt', sql.DateTimeOffset, ts);


const result = await request.query(query);
const insertedId = result.recordset && result.recordset[0] && result.recordset[0].id;
return res.json({ success: true, id: insertedId });
}catch(err){
console.error('Insert error', err);
return res.status(500).json({ error: 'Server error' });
}
});


// Health
app.get('/healthz', (req, res) => res.json({ status: 'ok' }));


// All other routes serve index.html
app.get('*', (req, res) => {
res.sendFile(path.join(__dirname, 'public', 'index.html'));
});


// Start
initDb().then(() => {
app.listen(PORT, () => console.log(`App listening on port ${PORT}`));
}).catch(err => {
console.error('Init DB failed', err);
});