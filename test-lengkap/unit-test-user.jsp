<%@ page contentType="text/html; charset=UTF-8" trimDirectiveWhitespaces="true" %>
<%@ page import="java.sql.*, java.util.*, java.io.*, java.nio.file.Path,java.net.URLEncoder,org.apache.commons.fileupload2.core.FileItem,org.apache.commons.fileupload2.core.DiskFileItemFactory,org.apache.commons.fileupload2.jakarta.servlet6.JakartaServletFileUpload,org.apache.commons.fileupload2.jakarta.servlet6.JakartaServletRequestContext, org.apache.commons.csv.*" %>
<%@ include file="../classes/config.jsp" %>
<%@ include file="test-util.jsp" %>
<%@ include file="../classes/db.jsp" %>
<%@ include file="../classes/var-util.jsp" %>
<%@ include file="../classes/role.jsp" %>
<%@ include file="../classes/user.jsp" %>
<%
int pass = 0;
int total = 8;
String msg = "";
String sql = "";
PreparedStatement ps = null;
ResultSet rs = null;

// =========================================================
// 1) Cek Objek
// =========================================================
try{
	UserObject obj = new UserObject();
	obj.username = "radit";
	obj.password = "ac43724f16e9241d990427ab7c8f4228";
	obj.kode_role = 1;
	
	pass++;
}catch(Exception e){
	msg += e.toString() + ";";
}

// =========================================================
// 2) Cek method list
// =========================================================
new TestUtil().resetDb();

Connection con = new Db().createConnection();

String sqlJml = "SELECT count(*) AS jml FROM user";
PreparedStatement psJml = con.prepareStatement(sqlJml);
ResultSet rsJml = psJml.executeQuery();
rsJml.next();

try{
	User obj = new User(con);
	
	List<UserObject> list = obj.list();
	
	if ( list.size() != rsJml.getInt("jml") )  throw new Exception("Jumlah List tidak sesuai");
	
	pass++;
}catch(Exception e){
	msg += e.toString() + ";";
}
con.close();


// =========================================================
// 3) Cek method get
// =========================================================
new TestUtil().resetDb();
con = new Db().createConnection();
String sqlGet1 = "SELECT * FROM user WHERE username = 'radit'";
PreparedStatement psGet1 = con.prepareStatement(sqlGet1);
ResultSet rsGet1 = psGet1.executeQuery();
if (rsGet1.next()){

	try{
		User obj = new User(con);
		
		UserObject data = obj.get("radit");
		
		if ( !data.username.equals("radit") || !rsGet1.getString("password").equals(data.password) || data.kode_role != rsGet1.getInt("kode_role") )  throw new Exception("Data tidak sesuai untuk username radit");
		
		pass++;
	}catch(Exception e){
		msg += e.toString() + ";";
	}
	
}
con.close();

// =========================================================
// 4) Cek method insert normal
// =========================================================
new TestUtil().resetDb();
con = new Db().createConnection();
try{
	
	UserObject uo = new UserObject();
	uo.username = "testuser";
	uo.password = "testpassword";
	uo.kode_role = 2;
	
	User obj = new User(con);
	
	obj.insert(uo);
	

	List<UserObject> daftar = obj.list();
	
	if ( daftar.size() != 4 ) throw new Exception("Gagal Proses Insert");
	
	pass++;
}catch(Exception e){
	msg += e.toString() + ";";
}
con.close();

// =========================================================
// 5) Cek method insert gagal (duplicate username)
// =========================================================
new TestUtil().resetDb();
con = new Db().createConnection();
try{
	
	UserObject uo = new UserObject();
	uo.username = "radit";
	uo.password = "newpassword";
	uo.kode_role = 1;
	
	User obj = new User(con);
	
	obj.insert(uo);
	
	msg +="gagal method insert,seharusnya gagal malah berhasil;";
	
	
}catch(Exception e){
	
	pass++;
	
}
con.close();

// =========================================================
// 6) Cek method updatePassword normal
// =========================================================
new TestUtil().resetDb();
con = new Db().createConnection();
try{
	
	String username = "radit";
	String newPassword = "newpassword123";
	
	User obj = new User(con);
	
	obj.updatePassword(username, newPassword);
	
	sql = "SELECT * FROM user WHERE username = ?";
	ps = con.prepareStatement(sql);
	ps.setString(1, username);
	rs = ps.executeQuery();
	
	if(rs.next()){
		// Password di database adalah MD5 hash
		// Kita cek apakah password sudah berubah dari yang lama
		String oldPasswordHash = "ac43724f16e9241d990427ab7c8f4228";
		if ( rs.getString("password").equals(oldPasswordHash) ) throw new Exception("cek method updatePassword normal gagal");
	}else{
		throw new Exception("cek method updatePassword normal gagal");
	}
	
	pass++;
	
}catch(Exception e){
	msg += e.toString() + ";";
	
	
}
con.close();

// =========================================================
// 7) Cek method updateKodeRole normal
// =========================================================
new TestUtil().resetDb();
con = new Db().createConnection();
try{
	
	String username = "mhs1";
	int newKodeRole = 2;
	
	User obj = new User(con);
	
	obj.updateKodeRole(username, newKodeRole);
	
	sql = "SELECT * FROM user WHERE username = ?";
	ps = con.prepareStatement(sql);
	ps.setString(1, username);
	rs = ps.executeQuery();
	
	if(rs.next()){
		if ( rs.getInt("kode_role") != newKodeRole ) throw new Exception("cek method updateKodeRole normal gagal");
	}else{
		throw new Exception("cek method updateKodeRole normal gagal");
	}
	
	pass++;
	
}catch(Exception e){
	msg += e.toString() + ";";
	
	
}
con.close();

// =========================================================
// 8) Cek method delete
// =========================================================
new TestUtil().resetDb();
con = new Db().createConnection();
try{
	
		
	User obj = new User(con);
	
	obj.delete("radit");
	
	sql = "SELECT * FROM user WHERE username = ?";
	ps = con.prepareStatement(sql);
	ps.setString(1, "radit");
	rs = ps.executeQuery();
	
	if(!rs.next()){
		throw new Exception("ini berarti benar");
	}
	
	msg +="gagal method delete,seharusnya gagal malah berhasil;";
	
	
}catch(Exception e){
	
	pass++;
	
}
con.close();

// =========================================================
// Reset DB kembali seperti semula + output hasil test
// =========================================================

new TestUtil().resetDb();

out.println("ResultTest:|"+pass+"|"+total+"|"+msg);
%>

