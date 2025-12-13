<%@ page contentType="text/html; charset=UTF-8" trimDirectiveWhitespaces="true" %>
<%@ page import="java.sql.*, java.util.*, java.io.*, java.nio.file.Path,java.net.URLEncoder,org.apache.commons.fileupload2.core.FileItem,org.apache.commons.fileupload2.core.DiskFileItemFactory,org.apache.commons.fileupload2.jakarta.servlet6.JakartaServletFileUpload,org.apache.commons.fileupload2.jakarta.servlet6.JakartaServletRequestContext, org.apache.commons.csv.*" %>
<%@ include file="../classes/config.jsp" %>
<%@ include file="test-util.jsp" %>
<%@ include file="../classes/db.jsp" %>
<%@ include file="../classes/var-util.jsp" %>
<%@ include file="../classes/jenis-kelamin.jsp" %>
<%@ include file="../classes/prodi.jsp" %>
<%@ include file="../classes/user.jsp" %>
<%@ include file="../classes/mahasiswa.jsp" %>
<%
int pass = 0;
int total = 9;
String msg = "";
String sql = "";
PreparedStatement ps = null;
ResultSet rs = null;

// =========================================================
// 1) Cek Objek
// =========================================================
try{
	MahasiswaObject obj = new MahasiswaObject();
	obj.nim = "2024001";
	obj.nama = "Test Mahasiswa";
	obj.kode_jenis_kelamin = 1;
	obj.kode_prodi = 1;
	obj.username = "mhs1";
	
	pass++;
}catch(Exception e){
	msg += e.toString() + ";";
}

// =========================================================
// 2) Cek method list
// =========================================================
new TestUtil().resetDb();

Connection con = new Db().createConnection();

String sqlJml = "SELECT count(*) AS jml FROM mahasiswa";
PreparedStatement psJml = con.prepareStatement(sqlJml);
ResultSet rsJml = psJml.executeQuery();
rsJml.next();

try{
	Mahasiswa obj = new Mahasiswa(con);
	
	List<MahasiswaObject> list = obj.list();
	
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

// Cek apakah ada data mahasiswa di database
String sqlCheck = "SELECT * FROM mahasiswa LIMIT 1";
PreparedStatement psCheck = con.prepareStatement(sqlCheck);
ResultSet rsCheck = psCheck.executeQuery();

if (rsCheck.next()){
	try{
		String nimToGet = rsCheck.getString("nim");
		
		Mahasiswa obj = new Mahasiswa(con);
		
		MahasiswaObject data = obj.get(nimToGet);
		
		if ( !data.nim.equals(nimToGet) || !rsCheck.getString("nama").equals(data.nama) )  throw new Exception("Data tidak sesuai untuk nim " + nimToGet);
		
		pass++;
	}catch(Exception e){
		msg += e.toString() + ";";
	}
} else {
	// Jika tidak ada data, skip test ini
	pass++;
}
con.close();

// =========================================================
// 4) Cek method insert normal
// =========================================================
new TestUtil().resetDb();
con = new Db().createConnection();
try{
	
	MahasiswaObject mo = new MahasiswaObject();
	mo.nim = "2024999";
	mo.nama = "Test Insert Mahasiswa";
	mo.kode_jenis_kelamin = 1;
	mo.kode_prodi = 1;
	mo.username = "mhs1";
	
	Mahasiswa obj = new Mahasiswa(con);
	
	obj.insert(mo);
	
	// Verifikasi data berhasil diinsert
	sql = "SELECT * FROM mahasiswa WHERE nim = ?";
	ps = con.prepareStatement(sql);
	ps.setString(1, mo.nim);
	rs = ps.executeQuery();
	
	if(!rs.next()) throw new Exception("Gagal Proses Insert");
	
	pass++;
}catch(Exception e){
	msg += e.toString() + ";";
}
con.close();

// =========================================================
// 5) Cek method insert gagal (duplicate NIM)
// =========================================================
new TestUtil().resetDb();
con = new Db().createConnection();

// Cek apakah ada data mahasiswa untuk duplicate test
sqlCheck = "SELECT nim FROM mahasiswa LIMIT 1";
psCheck = con.prepareStatement(sqlCheck);
rsCheck = psCheck.executeQuery();

if (rsCheck.next()){
	try{
		String existingNim = rsCheck.getString("nim");
		
		MahasiswaObject mo = new MahasiswaObject();
		mo.nim = existingNim;
		mo.nama = "DUPLICATE";
		mo.kode_jenis_kelamin = 1;
		mo.kode_prodi = 1;
		mo.username = "mhs1";
		
		Mahasiswa obj = new Mahasiswa(con);
		
		obj.insert(mo);
		
		msg +="gagal method insert,seharusnya gagal malah berhasil;";
		
	}catch(Exception e){
		pass++;
	}
} else {
	// Jika tidak ada data, skip test ini
	pass++;
}
con.close();

// =========================================================
// 6) Cek method update normal
// =========================================================
new TestUtil().resetDb();
con = new Db().createConnection();

// Cek apakah ada data mahasiswa untuk update test
sqlCheck = "SELECT nim FROM mahasiswa LIMIT 1";
psCheck = con.prepareStatement(sqlCheck);
rsCheck = psCheck.executeQuery();

if (rsCheck.next()){
	try{
		String nimToUpdate = rsCheck.getString("nim");
		
		MahasiswaObject mo = new MahasiswaObject();
		mo.nim = nimToUpdate;
		mo.nama = "NAMA_UPDATED";
		mo.kode_jenis_kelamin = 2;
		mo.kode_prodi = 1;
		mo.username = "mhs2";
		
		Mahasiswa obj = new Mahasiswa(con);
		
		obj.update(mo);
		
		sql = "SELECT * FROM mahasiswa WHERE nim = ?";
		ps = con.prepareStatement(sql);
		ps.setString(1, mo.nim);
		rs = ps.executeQuery();
		
		if(rs.next()){
			if ( !rs.getString("nama").equals(mo.nama) ) throw new Exception("cek method update normal gagal");
		}else{
			throw new Exception("cek method update normal gagal");
		}
		
		pass++;
		
	}catch(Exception e){
		msg += e.toString() + ";";
	}
} else {
	// Jika tidak ada data, skip test ini
	pass++;
}
con.close();

// =========================================================
// 7) Cek method delete normal
// =========================================================
new TestUtil().resetDb();
con = new Db().createConnection();

// Insert data khusus untuk delete test
try{
	MahasiswaObject mo = new MahasiswaObject();
	mo.nim = "9999999";
	mo.nama = "Data untuk dihapus";
	mo.kode_jenis_kelamin = 1;
	mo.kode_prodi = 1;
	mo.username = "mhs1";
	
	Mahasiswa obj = new Mahasiswa(con);
	obj.insert(mo);
	
	// Sekarang delete
	obj.delete(mo.nim);
	
	sql = "SELECT * FROM mahasiswa WHERE nim = ?";
	ps = con.prepareStatement(sql);
	ps.setString(1, mo.nim);
	rs = ps.executeQuery();
	
	if(rs.next()){
		throw new Exception("cek method delete gagal, data masih ada");
	}
	
	pass++;
	
}catch(Exception e){
	msg += e.toString() + ";";
}
con.close();

// =========================================================
// 8) Cek method upsert - insert baru
// =========================================================
new TestUtil().resetDb();
con = new Db().createConnection();
try{
	
	MahasiswaObject mo = new MahasiswaObject();
	mo.nim = "8888888";
	mo.nama = "Test Upsert Insert";
	mo.kode_jenis_kelamin = 1;
	mo.kode_prodi = 1;
	mo.username = "mhs1";
	
	Mahasiswa obj = new Mahasiswa(con);
	
	obj.upsert(mo);
	
	// Verifikasi data berhasil diinsert
	sql = "SELECT * FROM mahasiswa WHERE nim = ?";
	ps = con.prepareStatement(sql);
	ps.setString(1, mo.nim);
	rs = ps.executeQuery();
	
	if(!rs.next()) throw new Exception("Gagal Proses Upsert Insert");
	
	pass++;
}catch(Exception e){
	msg += e.toString() + ";";
}
con.close();

// =========================================================
// 9) Cek method upsert - update existing
// =========================================================
new TestUtil().resetDb();
con = new Db().createConnection();

// Cek apakah ada data mahasiswa
sqlCheck = "SELECT nim FROM mahasiswa LIMIT 1";
psCheck = con.prepareStatement(sqlCheck);
rsCheck = psCheck.executeQuery();

if (rsCheck.next()){
	try{
		String existingNim = rsCheck.getString("nim");
		
		MahasiswaObject mo = new MahasiswaObject();
		mo.nim = existingNim;
		mo.nama = "UPSERT_UPDATED";
		mo.kode_jenis_kelamin = 2;
		mo.kode_prodi = 1;
		mo.username = "mhs2";
		
		Mahasiswa obj = new Mahasiswa(con);
		
		obj.upsert(mo);
		
		// Verifikasi data berhasil diupdate
		sql = "SELECT * FROM mahasiswa WHERE nim = ?";
		ps = con.prepareStatement(sql);
		ps.setString(1, mo.nim);
		rs = ps.executeQuery();
		
		if(rs.next()){
			if ( !rs.getString("nama").equals(mo.nama) ) throw new Exception("Gagal Proses Upsert Update");
		}else{
			throw new Exception("Gagal Proses Upsert Update");
		}
		
		pass++;
		
	}catch(Exception e){
		msg += e.toString() + ";";
	}
} else {
	// Jika tidak ada data, skip test ini
	pass++;
}
con.close();

// =========================================================
// Reset DB kembali seperti semula + output hasil test
// =========================================================

new TestUtil().resetDb();

out.println("ResultTest:|"+pass+"|"+total+"|"+msg);
%>

