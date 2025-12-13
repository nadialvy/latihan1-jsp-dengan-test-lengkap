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
int total = 6;
String msg = "";

// =========================================================
// 1) Cek Object UserLogin
// =========================================================
try{
	UserLogin ul = new UserLogin();
	ul.username = "radit";
	ul.password = "rahasia";
	
	pass++;
}catch(Exception e){
	msg += e.toString() + ";";
}

// =========================================================
// 2) Login Sukses - Username dan Password Benar
// =========================================================
new TestUtil().resetDb();

Connection con = new Db().createConnection();

try{
	User user = new User(con);
	
	UserLogin ul = new UserLogin();
	ul.username = "radit";
	ul.password = "rahasia"; // Password asli sebelum di-hash
	
	boolean isLogin = user.login(ul);
	
	if ( !isLogin ) throw new Exception("Login seharusnya berhasil dengan username dan password yang benar");
	
	pass++;
}catch(Exception e){
	msg += e.toString() + ";";
}
con.close();

// =========================================================
// 3) Login Gagal - Username Benar, Password Salah
// =========================================================
new TestUtil().resetDb();
con = new Db().createConnection();

try{
	User user = new User(con);
	
	UserLogin ul = new UserLogin();
	ul.username = "radit";
	ul.password = "passwordsalah";
	
	boolean isLogin = user.login(ul);
	
	if ( isLogin ) {
		msg += "Login seharusnya gagal dengan password salah;";
	} else {
		pass++;
	}
}catch(Exception e){
	msg += e.toString() + ";";
}
con.close();

// =========================================================
// 4) Login Gagal - Username Tidak Ada
// =========================================================
new TestUtil().resetDb();
con = new Db().createConnection();

try{
	User user = new User(con);
	
	UserLogin ul = new UserLogin();
	ul.username = "usertidakada";
	ul.password = "passwordapapun";
	
	boolean isLogin = user.login(ul);
	
	if ( isLogin ) {
		msg += "Login seharusnya gagal dengan username yang tidak ada;";
	} else {
		pass++;
	}
}catch(Exception e){
	msg += e.toString() + ";";
}
con.close();

// =========================================================
// 5) Login dengan Username mhs1
// =========================================================
new TestUtil().resetDb();
con = new Db().createConnection();

try{
	User user = new User(con);
	
	UserLogin ul = new UserLogin();
	ul.username = "mhs1";
	ul.password = "mhs1"; // Sesuaikan dengan password yang ada di dump
	
	boolean isLogin = user.login(ul);
	
	if ( !isLogin ) throw new Exception("Login seharusnya berhasil dengan username mhs1");
	
	pass++;
}catch(Exception e){
	msg += e.toString() + ";";
}
con.close();

// =========================================================
// 6) Login Sukses dan Cek Data User
// =========================================================
new TestUtil().resetDb();
con = new Db().createConnection();

try{
	User user = new User(con);
	
	UserLogin ul = new UserLogin();
	ul.username = "radit";
	ul.password = "rahasia";
	
	boolean isLogin = user.login(ul);
	
	if ( isLogin ) {
		// Ambil data user untuk verifikasi
		UserObject userData = user.get(ul.username);
		
		if ( !userData.username.equals("radit") ) throw new Exception("Username tidak sesuai");
		if ( userData.kode_role != 1 ) throw new Exception("Role tidak sesuai, seharusnya admin (kode 1)");
		
		pass++;
	} else {
		throw new Exception("Login seharusnya berhasil");
	}
}catch(Exception e){
	msg += e.toString() + ";";
}
con.close();

// =========================================================
// Reset DB kembali seperti semula + output hasil test
// =========================================================

new TestUtil().resetDb();

out.println("ResultTest:|"+pass+"|"+total+"|"+msg);
%>

