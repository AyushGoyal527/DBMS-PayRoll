require('dotenv').config();
const mysql = require('mysql2/promise');
const bcrypt = require('bcryptjs');
(async () => {
 const db = await mysql.createConnection({
  host:process.env.DB_HOST,port:process.env.DB_PORT,user:process.env.DB_USER,
  password:process.env.DB_PASSWORD,database:process.env.DB_NAME
 });
 const adminHash = await bcrypt.hash('Admin@123',10);
 const empHash = await bcrypt.hash('Employee@123',10);
 await db.execute(`INSERT INTO UserAccount(employee_id,email,password_hash,role)
 VALUES(NULL,'admin@paytrack.local',?,'HR_ADMIN')
 ON DUPLICATE KEY UPDATE password_hash=VALUES(password_hash),role='HR_ADMIN'`,[adminHash]);
 for(let id=1;id<=10;id++){
  const [rows]=await db.execute('SELECT email FROM Employee WHERE employee_id=?',[id]);
  if(rows.length) await db.execute(`INSERT INTO UserAccount(employee_id,email,password_hash,role)
   VALUES(?,?,?,'EMPLOYEE') ON DUPLICATE KEY UPDATE password_hash=VALUES(password_hash)`,
   [id,`emp${id}@paytrack.local`,empHash]);
 }
 await db.end(); console.log('Demo users created/updated.');
})().catch(e=>{console.error(e);process.exit(1)});
