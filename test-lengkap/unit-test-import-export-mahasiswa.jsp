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
int total = 8;
String msg = "";

Config cfg = new Config();
VarUtil varUtil = new VarUtil();

// =========================================================
// 1) Cek MahasiswaObject.header() - untuk template CSV
// =========================================================
try{
	MahasiswaObject mo = new MahasiswaObject();
	String[] header = mo.header();
	
	if ( header.length != 5 ) throw new Exception("Header seharusnya 5 kolom");
	if ( !header[0].equals("nim") ) throw new Exception("Kolom 0 seharusnya nim");
	if ( !header[1].equals("nama") ) throw new Exception("Kolom 1 seharusnya nama");
	if ( !header[2].equals("kode_jenis_kelamin") ) throw new Exception("Kolom 2 seharusnya kode_jenis_kelamin");
	if ( !header[3].equals("kode_prodi") ) throw new Exception("Kolom 3 seharusnya kode_prodi");
	if ( !header[4].equals("username") ) throw new Exception("Kolom 4 seharusnya username");
	
	pass++;
}catch(Exception e){
	msg += e.toString() + ";";
}

// =========================================================
// 2) Test Export CSV - Generate CSV dari data mahasiswa
// =========================================================
new TestUtil().resetDb();

Connection con = new Db().createConnection();

try{
	Mahasiswa mahasiswa = new Mahasiswa(con);
	List<MahasiswaObject> daftar = mahasiswa.list();
	
	// Simulasi export CSV
	StringBuilder csvContent = new StringBuilder();
	
	MahasiswaObject mo = new MahasiswaObject();
	String[] header = mo.header();
	
	// Header
	for(int i=0; i<header.length; i++){
		csvContent.append(header[i]);
		if ( i != header.length - 1 ) csvContent.append(",");
	}
	csvContent.append("\n");
	
	// Data
	for(MahasiswaObject mObj : daftar){
		csvContent.append(mObj.nim).append(",");
		csvContent.append(mObj.nama).append(",");
		csvContent.append(mObj.kode_jenis_kelamin).append(",");
		csvContent.append(mObj.kode_prodi).append(",");
		csvContent.append(mObj.username);
		csvContent.append("\n");
	}
	
	// Verifikasi CSV content
	if ( !csvContent.toString().contains("nim,nama,kode_jenis_kelamin,kode_prodi,username") ) {
		throw new Exception("CSV header tidak sesuai");
	}
	
	pass++;
}catch(Exception e){
	msg += e.toString() + ";";
}
con.close();

// =========================================================
// 3) Test Import CSV - Parse CSV line dengan CSVParser
// =========================================================
try{
	String csvLine = "2024001,Test Mahasiswa,1,1,mhs1";
	
	CSVParser parser = CSVParser.parse(csvLine, CSVFormat.DEFAULT);
	List<CSVRecord> daftarRecord = parser.getRecords();
	CSVRecord record = daftarRecord.get(0);
	
	if ( !record.get(0).equals("2024001") ) throw new Exception("NIM tidak sesuai");
	if ( !record.get(1).equals("Test Mahasiswa") ) throw new Exception("Nama tidak sesuai");
	if ( !record.get(2).equals("1") ) throw new Exception("Kode jenis kelamin tidak sesuai");
	if ( !record.get(3).equals("1") ) throw new Exception("Kode prodi tidak sesuai");
	if ( !record.get(4).equals("mhs1") ) throw new Exception("Username tidak sesuai");
	
	pass++;
}catch(Exception e){
	msg += e.toString() + ";";
}

// =========================================================
// 4) Test Import CSV - Insert mahasiswa dari CSV data
// =========================================================
new TestUtil().resetDb();
con = new Db().createConnection();

try{
	Mahasiswa mahasiswa = new Mahasiswa(con);
	
	// Simulasi baca CSV dan insert
	String csvLine = "9999999,Mahasiswa Import Test,1,1,mhs1";
	
	CSVParser parser = CSVParser.parse(csvLine, CSVFormat.DEFAULT);
	List<CSVRecord> daftarRecord = parser.getRecords();
	CSVRecord record = daftarRecord.get(0);
	
	MahasiswaObject mo = new MahasiswaObject();
	mo.nim = varUtil.parseString(record.get(0));
	mo.nama = varUtil.parseString(record.get(1));
	mo.kode_jenis_kelamin = varUtil.parseInt(record.get(2));
	mo.kode_prodi = varUtil.parseInt(record.get(3));
	mo.username = varUtil.parseString(record.get(4));
	
	mahasiswa.insert(mo);
	
	// Verifikasi data berhasil diinsert
	MahasiswaObject verify = mahasiswa.get(mo.nim);
	if ( verify.nim == null ) throw new Exception("Data tidak berhasil diinsert");
	
	pass++;
}catch(Exception e){
	msg += e.toString() + ";";
}
con.close();

// =========================================================
// 5) Test Import CSV - Upsert mahasiswa dari CSV (insert)
// =========================================================
new TestUtil().resetDb();
con = new Db().createConnection();

try{
	Mahasiswa mahasiswa = new Mahasiswa(con);
	
	String csvLine = "8888888,Mahasiswa Upsert Insert,2,1,mhs2";
	
	CSVParser parser = CSVParser.parse(csvLine, CSVFormat.DEFAULT);
	List<CSVRecord> daftarRecord = parser.getRecords();
	CSVRecord record = daftarRecord.get(0);
	
	MahasiswaObject mo = new MahasiswaObject();
	mo.nim = varUtil.parseString(record.get(0));
	mo.nama = varUtil.parseString(record.get(1));
	mo.kode_jenis_kelamin = varUtil.parseInt(record.get(2));
	mo.kode_prodi = varUtil.parseInt(record.get(3));
	mo.username = varUtil.parseString(record.get(4));
	
	mahasiswa.upsert(mo);
	
	// Verifikasi data berhasil diinsert
	MahasiswaObject verify = mahasiswa.get(mo.nim);
	if ( !verify.nama.equals("Mahasiswa Upsert Insert") ) throw new Exception("Upsert insert gagal");
	
	pass++;
}catch(Exception e){
	msg += e.toString() + ";";
}
con.close();

// =========================================================
// 6) Test Import CSV - Upsert mahasiswa dari CSV (update)
// =========================================================
new TestUtil().resetDb();
con = new Db().createConnection();

try{
	Mahasiswa mahasiswa = new Mahasiswa(con);
	
	// Cek apakah ada data mahasiswa
	List<MahasiswaObject> daftar = mahasiswa.list();
	
	if ( daftar.size() > 0 ) {
		MahasiswaObject existing = daftar.get(0);
		
		String csvLine = existing.nim + ",Nama Diupdate Via CSV,2,1,mhs2";
		
		CSVParser parser = CSVParser.parse(csvLine, CSVFormat.DEFAULT);
		List<CSVRecord> daftarRecord = parser.getRecords();
		CSVRecord record = daftarRecord.get(0);
		
		MahasiswaObject mo = new MahasiswaObject();
		mo.nim = varUtil.parseString(record.get(0));
		mo.nama = varUtil.parseString(record.get(1));
		mo.kode_jenis_kelamin = varUtil.parseInt(record.get(2));
		mo.kode_prodi = varUtil.parseInt(record.get(3));
		mo.username = varUtil.parseString(record.get(4));
		
		mahasiswa.upsert(mo);
		
		// Verifikasi data berhasil diupdate
		MahasiswaObject verify = mahasiswa.get(mo.nim);
		if ( !verify.nama.equals("Nama Diupdate Via CSV") ) throw new Exception("Upsert update gagal");
	}
	
	pass++;
}catch(Exception e){
	msg += e.toString() + ";";
}
con.close();

// =========================================================
// 7) Test Temp Directory untuk Upload File
// =========================================================
try{
	String tempDir = cfg.getTempDir();
	
	// Cek apakah temp dir sudah dikonfigurasi
	if ( tempDir == null || tempDir.isEmpty() ) {
		throw new Exception("Temp directory belum dikonfigurasi");
	}
	
	// Cek apakah path valid (untuk Linux container)
	if ( !tempDir.startsWith("/") ) {
		throw new Exception("Temp directory path tidak valid untuk Linux");
	}
	
	pass++;
}catch(Exception e){
	msg += e.toString() + ";";
}

// =========================================================
// 8) Test Import CSV - Error handling untuk data tidak valid
// =========================================================
new TestUtil().resetDb();
con = new Db().createConnection();

try{
	Mahasiswa mahasiswa = new Mahasiswa(con);
	
	// CSV dengan kode_jenis_kelamin tidak valid
	String csvLine = "7777777,Test Error,999,1,mhs1";
	
	CSVParser parser = CSVParser.parse(csvLine, CSVFormat.DEFAULT);
	List<CSVRecord> daftarRecord = parser.getRecords();
	CSVRecord record = daftarRecord.get(0);
	
	MahasiswaObject mo = new MahasiswaObject();
	mo.nim = varUtil.parseString(record.get(0));
	mo.nama = varUtil.parseString(record.get(1));
	mo.kode_jenis_kelamin = varUtil.parseInt(record.get(2));
	mo.kode_prodi = varUtil.parseInt(record.get(3));
	mo.username = varUtil.parseString(record.get(4));
	
	try {
		mahasiswa.upsert(mo);
		// Jika sampai sini berarti insert berhasil padahal seharusnya error
		msg += "Import seharusnya gagal dengan kode_jenis_kelamin tidak valid;";
	} catch (Exception insertError) {
		// Expected error (foreign key constraint)
		pass++;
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

