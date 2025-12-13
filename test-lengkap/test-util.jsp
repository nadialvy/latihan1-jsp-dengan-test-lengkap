<%
class TestUtil{
	public String myRootPass(){
		return "rahasia";
	}
	
	public String myDbHost(){
		return "db"; // Docker service name
	}
	
	public String myCliDir(){
		return "/usr/bin"; // Linux path
	}
	
	public String webInfDir(){
		return "/usr/local/tomcat/webapps/ROOT/WEB-INF";
	}
	
	public String myCli(){
		return "mysql"; // MySQL client in PATH
	}
	
	public String sqlFile(){
		return webInfDir()+"/dump-latihan1jsp-202511062206.sql";
	}
	
	public void resetDb() throws Exception {
		
		TestUtil t = new TestUtil();
		Config cfg = new Config();
		
		String[] cmdHapusDb = {
			t.myCli(), 
			"-h", t.myDbHost(),
			"-u", "root", 
			"-p"+t.myRootPass(), 
			"-e", "DROP DATABASE "+cfg.getDatabaseName()
		};
		
		Process p1 = Runtime.getRuntime().exec(cmdHapusDb);
		
		int exitCode1 = p1.waitFor(); 
		if (exitCode1 != 0) {
			System.out.println("Gagal Drop Database. Exit code: " + exitCode1);
		}
		
		String[] cmdCreateDb = {
			t.myCli(), 
			"-h", t.myDbHost(),
			"-u", "root", 
			"-p"+t.myRootPass(), 
			"-e", "CREATE DATABASE "+cfg.getDatabaseName()
		};
		
		Process p2 = Runtime.getRuntime().exec(cmdCreateDb);

		
		int exitCode2 = p2.waitFor();
		if (exitCode2 != 0) {
			System.out.println("Gagal Create Database. Exit code: " + exitCode2);
		}
		
		String[] cmdPopulateDb = {
			t.myCli(), 
			"-h", t.myDbHost(),
			"-u", "root", 
			"-p" + t.myRootPass(), 
			"-D", cfg.getDatabaseName() 
		};

		Process p3 = Runtime.getRuntime().exec(cmdPopulateDb);


		
		try (OutputStream stdin = p3.getOutputStream();
			 FileInputStream fileInputStream = new FileInputStream(t.sqlFile())) {
			
			
			byte[] buffer = new byte[1024];
			int bytesRead;
			while ((bytesRead = fileInputStream.read(buffer)) != -1) {
				stdin.write(buffer, 0, bytesRead);
			}
			stdin.flush();
		} // Otomatis close stream di sini

		int exitCode3 = p3.waitFor();
		

		
		if (exitCode3 != 0) {
			
			System.out.println("Gagal Populate Database. Exit code: " + exitCode3);
			
			// error dari mysql client
			java.io.BufferedReader errorReader = new java.io.BufferedReader(
				new java.io.InputStreamReader(p3.getErrorStream())
			);
			String line;
			System.out.println("--- ERROR LOG DARI MYSQL ---");
			while ((line = errorReader.readLine()) != null) {
				System.out.println(line);
			}
		} 
	} 
}
%>