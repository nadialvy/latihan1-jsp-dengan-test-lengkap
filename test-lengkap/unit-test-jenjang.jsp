<%@ page contentType="text/html; charset=UTF-8" trimDirectiveWhitespaces="true" %>

<%@ page import="
    java.sql.*,
    java.util.*,
    java.io.*,
    java.nio.file.Path,
    java.net.URLEncoder,
    org.apache.commons.fileupload2.core.FileItem,
    org.apache.commons.fileupload2.core.DiskFileItemFactory,
    org.apache.commons.fileupload2.jakarta.servlet6.JakartaServletFileUpload,
    org.apache.commons.fileupload2.jakarta.servlet6.JakartaServletRequestContext,
    org.apache.commons.csv.*
" %>

<%@ include file="../classes/config.jsp" %>
<%@ include file="test-util.jsp" %>
<%@ include file="../classes/db.jsp" %>
<%@ include file="../classes/var-util.jsp" %>
<%@ include file="../classes/jenjang.jsp" %>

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
    try {
        JenjangObject obj = new JenjangObject();
        obj.kode = 1;
        obj.nama = "S1";
        pass++;
    } catch (Exception e) {
        msg += e.toString() + ";";
    }

    // =========================================================
    // 2) Cek method list
    // =========================================================
    new TestUtil().resetDb();
    Connection con = new Db().createConnection();

    String sqlJml = "SELECT count(*) AS jml FROM jenjang";
    PreparedStatement psJml = con.prepareStatement(sqlJml);
    ResultSet rsJml = psJml.executeQuery();
    rsJml.next();

    try {
        Jenjang obj = new Jenjang(con);
        List<JenjangObject> list = obj.list();

        if (list.size() != rsJml.getInt("jml")) {
            throw new Exception("Jumlah List tidak 5");
        }
        pass++;
    } catch (Exception e) {
        msg += e.toString() + ";";
    }
    con.close();

    // =========================================================
    // 3) Cek method get
    // =========================================================
    new TestUtil().resetDb();
    con = new Db().createConnection();

    String sqlGet1 = "SELECT * FROM jenjang WHERE kode = 1";
    PreparedStatement psGet1 = con.prepareStatement(sqlGet1);
    ResultSet rsGet1 = psGet1.executeQuery();

    if (rsGet1.next()) {
        try {
            Jenjang obj = new Jenjang(con);
            JenjangObject data = obj.get(1);

            if (data.kode != 1 || !rsGet1.getString("nama").equals(data.nama)) {
                throw new Exception("Data tidak sesuai untuk id 1");
            }
            pass++;
        } catch (Exception e) {
            msg += e.toString() + ";";
        }
    }
    con.close();

    // =========================================================
    // 4) Cek method insert normal
    // =========================================================
    new TestUtil().resetDb();
    con = new Db().createConnection();

    try {
        JenjangObject jo = new JenjangObject();
        jo.kode = 6;
        jo.nama = "S4";

        Jenjang obj = new Jenjang(con);
        obj.insert(jo);

        List<JenjangObject> daftar = obj.list();
        if (daftar.size() != 6) {
            throw new Exception("Gagal Proses Insert");
        }
        pass++;
    } catch (Exception e) {
        msg += e.toString() + ";";
    }
    con.close();

    // =========================================================
    // 5) Cek method insert gagal (duplicate)
    // =========================================================
    new TestUtil().resetDb();
    con = new Db().createConnection();

    try {
        JenjangObject jo = new JenjangObject();
        jo.kode = 1;
        jo.nama = "DUPLICATE";

        Jenjang obj = new Jenjang(con);
        obj.insert(jo);

        msg += "gagal method insert,seharusnya gagal malah berhasil;";
    } catch (Exception e) {
        pass++;
    }
    con.close();

    // =========================================================
    // 6) Cek method update normal
    // =========================================================
    new TestUtil().resetDb();
    con = new Db().createConnection();

    try {
        JenjangObject jo = new JenjangObject();
        jo.kode = 2;
        jo.nama = "S2_UPDATED";

        Jenjang obj = new Jenjang(con);
        obj.update(jo);

        sql = "SELECT * FROM jenjang WHERE kode = ?";
        ps = con.prepareStatement(sql);
        ps.setInt(1, jo.kode);
        rs = ps.executeQuery();

        if (rs.next()) {
            if (!rs.getString("nama").equals(jo.nama)) {
                throw new Exception("cek method update normal gagal");
            }
        } else {
            throw new Exception("cek method update normal gagal");
        }

        pass++;
    } catch (Exception e) {
        msg += e.toString() + ";";
    }
    con.close();

    // =========================================================
    // 7) Cek method update gagal (kode tidak ada)
    // =========================================================
    new TestUtil().resetDb();
    con = new Db().createConnection();

    try {
        JenjangObject jo = new JenjangObject();
        jo.kode = 99;
        jo.nama = "JENJANG_TIDAK_ADA";

        Jenjang obj = new Jenjang(con);
        obj.update(jo);

        sql = "SELECT * FROM jenjang WHERE kode = ?";
        ps = con.prepareStatement(sql);
        ps.setInt(1, jo.kode);
        rs = ps.executeQuery();

        if (rs.next()) {
            if (!rs.getString("nama").equals(jo.nama)) {
                throw new Exception("ini berarti benar");
            }
        } else {
            throw new Exception("ini berarti benar");
        }

        msg += "gagal method update,seharusnya gagal malah berhasil;";
    } catch (Exception e) {
        pass++;
    }
    con.close();

    // =========================================================
    // 8) Cek method delete
    // =========================================================
    new TestUtil().resetDb();
    con = new Db().createConnection();

    try {
        Jenjang obj = new Jenjang(con);
        obj.delete(1);

        sql = "SELECT * FROM jenjang WHERE kode = ?";
        ps = con.prepareStatement(sql);
        ps.setInt(1, 1);
        rs = ps.executeQuery();

        if (!rs.next()) {
            throw new Exception("ini berarti benar");
        }

        msg += "gagal method delete,seharusnya gagal malah berhasil;";
    } catch (Exception e) {
        pass++;
    }
    con.close();

    // =========================================================
    // Reset DB kembali seperti semula + output hasil test
    // =========================================================
    new TestUtil().resetDb();
    out.println("ResultTest:|" + pass + "|" + total + "|" + msg);
%>
