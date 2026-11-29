require('dotenv').config();
const express=require('express');
const session=require('express-session');
const mysql=require('mysql2/promise');
const bcrypt=require('bcryptjs');
const path=require('path');
const app=express();
const pool=mysql.createPool({
 host:process.env.DB_HOST||'127.0.0.1',port:Number(process.env.DB_PORT||3306),
 user:process.env.DB_USER||'root',password:process.env.DB_PASSWORD||'',
 database:process.env.DB_NAME||'paytrack_db',waitForConnections:true,
 connectionLimit:10,decimalNumbers:true
});
app.use(express.json());
app.use(express.urlencoded({extended:true}));
app.use(session({secret:process.env.SESSION_SECRET||'dev-only-change-this-secret',
 resave:false,saveUninitialized:false,cookie:{httpOnly:true,sameSite:'lax',maxAge:8*60*60*1000}}));
app.use(express.static(path.join(__dirname,'public')));
const asyncRoute=fn=>(req,res,next)=>Promise.resolve(fn(req,res,next)).catch(next);
function signedIn(req,res,next){if(!req.session.user)return res.status(401).json({error:'Please sign in'});next();}
function hrOnly(req,res,next){if(req.session.user?.role!=='HR_ADMIN')return res.status(403).json({error:'HR/Admin access required'});next();}
app.get('/api/me',(req,res)=>res.json({user:req.session.user||null}));
app.post('/api/login',asyncRoute(async(req,res)=>{
 const {email,password}=req.body;
 const [rows]=await pool.execute('SELECT user_id,employee_id,email,password_hash,role FROM UserAccount WHERE email=? AND is_active=1',[email||'']);
 if(!rows.length||!await bcrypt.compare(password||'',rows[0].password_hash))return res.status(401).json({error:'Invalid email or password'});
 const u=rows[0]; req.session.user={user_id:u.user_id,employee_id:u.employee_id,email:u.email,role:u.role};
 res.json({user:req.session.user});
}));
app.post('/api/logout',(req,res)=>req.session.destroy(()=>res.json({ok:true})));
app.get('/api/dashboard',signedIn,asyncRoute(async(req,res)=>{
 if(req.session.user.role==='HR_ADMIN'){
  const [[counts]]=await pool.query(`SELECT (SELECT COUNT(*) FROM Employee WHERE employment_status='ACTIVE') employees,
   (SELECT COUNT(*) FROM Attendance WHERE attendance_date>=DATE_FORMAT(CURDATE(),'%Y-%m-01')) attendance_records,
   (SELECT COUNT(*) FROM \`Leave\` WHERE status='PENDING') pending_leaves,
   (SELECT COALESCE(SUM(net_pay),0) FROM Payroll WHERE payroll_month=DATE_FORMAT(CURDATE(),'%Y-%m-01')) monthly_payroll`);
  return res.json({role:'HR_ADMIN',counts});
 }
 const id=req.session.user.employee_id;
 const [[summary]]=await pool.execute(`SELECT COUNT(*) records,SUM(status='PRESENT') present_days,
  SUM(late_minutes>0) late_marks FROM Attendance WHERE employee_id=?`,[id]);
 const [payroll]=await pool.execute('SELECT payroll_month,gross_pay,tax_deduction,other_deductions,net_pay FROM Payroll WHERE employee_id=? ORDER BY payroll_month DESC',[id]);
 res.json({role:'EMPLOYEE',summary,payroll});
}));
app.get('/api/employees',signedIn,hrOnly,asyncRoute(async(req,res)=>{
 const [rows]=await pool.query(`SELECT employee_id,first_name,last_name,email,department,designation,date_of_joining,employment_status FROM Employee ORDER BY employee_id`);
 res.json(rows);
}));
app.post('/api/employees',signedIn,hrOnly,asyncRoute(async(req,res)=>{
 const {first_name,last_name,email,department,designation,date_of_joining,basic_salary,hra,other_allowances}=req.body;
 const c=await pool.getConnection();
 try{
  await c.beginTransaction();
  const [r]=await c.execute(`INSERT INTO Employee(first_name,last_name,email,department,designation,date_of_joining)
   VALUES(?,?,?,?,?,?)`,[first_name,last_name,email,department,designation,date_of_joining]);
  await c.execute(`INSERT INTO Salary(employee_id,basic_salary,hra,other_allowances,effective_from)
   VALUES(?,?,?,?,?)`,[r.insertId,Number(basic_salary),Number(hra||0),Number(other_allowances||0),date_of_joining]);
  await c.commit(); res.status(201).json({employee_id:r.insertId});
 }catch(e){await c.rollback();throw e;}finally{c.release();}
}));
app.get('/api/attendance',signedIn,asyncRoute(async(req,res)=>{
 const own=req.session.user.role==='EMPLOYEE';
 const id=own?req.session.user.employee_id:Number(req.query.employee_id||0);
 const [rows]=await pool.execute(`SELECT attendance_date,check_in,check_out,status,late_minutes,remarks
 FROM Attendance WHERE employee_id=? ORDER BY attendance_date DESC LIMIT 100`,[id]);
 res.json(rows);
}));
app.post('/api/attendance',signedIn,hrOnly,asyncRoute(async(req,res)=>{
 const {employee_id,attendance_date,check_in,check_out,status,late_minutes}=req.body;
 const [r]=await pool.execute(`INSERT INTO Attendance(employee_id,attendance_date,check_in,check_out,status,late_minutes)
 VALUES(?,?,?,?,?,?)`,[employee_id,attendance_date,check_in||null,check_out||null,status,Number(late_minutes||0)]);
 res.status(201).json({attendance_id:r.insertId});
}));
app.get('/api/payroll',signedIn,asyncRoute(async(req,res)=>{
 const own=req.session.user.role==='EMPLOYEE';
 const id=own?req.session.user.employee_id:Number(req.query.employee_id||0);
 const [rows]=await pool.execute(`SELECT payroll_month,working_days,present_days,gross_pay,tax_deduction,other_deductions,net_pay
 FROM Payroll WHERE employee_id=? ORDER BY payroll_month DESC`,[id]);
 res.json(rows);
}));
app.post('/api/payroll/generate',signedIn,hrOnly,asyncRoute(async(req,res)=>{
 const {employee_id,payroll_month,working_days,present_days,other_deductions}=req.body;
 const c=await pool.getConnection();
 try{
  await c.beginTransaction();
  await c.query('CALL sp_calculate_salary(?,?,?,?,?)',[Number(employee_id),payroll_month,
   Number(working_days),Number(present_days),Number(other_deductions||0)]);
  await c.commit(); res.json({message:'Payroll generated successfully'});
 }catch(e){await c.rollback();throw e;}finally{c.release();}
}));
app.get('/api/reports/late',signedIn,hrOnly,asyncRoute(async(req,res)=>{
 const [rows]=await pool.query(`SELECT e.employee_id,CONCAT(e.first_name,' ',e.last_name) employee,
  a.attendance_date,a.check_in,a.late_minutes FROM Attendance a JOIN Employee e USING(employee_id)
  WHERE a.late_minutes>0 ORDER BY a.attendance_date DESC LIMIT 250`);
 res.json(rows);
}));
app.use((err,req,res,next)=>{console.error(err);res.status(400).json({error:err.sqlMessage||err.message||'Request failed'});});
const port=process.env.PORT||3000;
app.listen(port,()=>console.log(`PayTrack running at http://localhost:${port}`));
