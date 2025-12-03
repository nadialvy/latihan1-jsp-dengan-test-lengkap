<%

class Db{
	
	public Connection createConnection() throws Exception{
		Class.forName("com.mysql.cj.jdbc.Driver"); 
		
		Config cfg = new Config();
		String url = "jdbc:mysql://"+cfg.getDatabaseHost()+"/"+cfg.getDatabaseName();
		return DriverManager.getConnection(url, cfg.getDatabaseUser(), cfg.getDatabasePass());
	}
	
}

%>