<%
// Kelas konfigurasi sederhana yang akan dikompilasi sebagai inner class JSP.
// Tidak boleh ada method static di dalam local/inner class, jadi semua method dibuat non-static.
class Config{

	public String getDatabaseName(){
		return "latihan1jsp";
	}
	
	public String getDatabaseHost(){
		// Gunakan hostname service MySQL di docker-compose (service: db, port: 3306)
		return "db:3306";
	}
	
	public String getDatabaseUser(){
		return "root";
	}
	
	public String getDatabasePass(){
		return "rahasia";
	}
	
	public String getTempDir(){
		// Direktori temp di dalam container (Linux)
		return "/tmp/latihan1jsp";
	}
	
}
%>