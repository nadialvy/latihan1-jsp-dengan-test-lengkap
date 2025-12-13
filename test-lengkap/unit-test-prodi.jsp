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
<%@ include file="../classes/prodi.jsp" %>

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
        ProdiObject obj = new ProdiObject();
        obj.kode = 1;
        obj.nama = "Sistem Informasi";
        obj.kode_jenjang = 1;
        pass++;
    } catch (Exception e) {
        msg += e.toString() + ";";
    }

    // =========================================================
    // 2) Cek method list
    // =========================================================
    new TestUtil().resetDb();
    Connection con = new Db().createConnection();

    String sqlJml = "SELECT count(*) AS jml FROM prodi";
    PreparedStatement psJml = con.prepareStatement(sqlJml);
    ResultSet rsJml = psJml.executeQuery();
    rsJml.next();

    try {
        Prodi obj = new Prodi(con);
        List<ProdiObject> list = obj.list();

        if (list.size() != rsJml.getInt("jml")) {
            throw new Exception("Jumlah List tidak 1");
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

    String sqlGet1 = "SELECT * FROM prodi WHERE kode = 1";
    PreparedStatement psGet1 = con.prepareStatement(sqlGet1);
    ResultSet rsGet1 = psGet1.executeQuery();

    if (rsGet1.next()) {
        try {
            Prodi obj = new Prodi(con);
            ProdiObject data = obj.get(1);

            if (data.kode != 1
                    || !rsGet1.getString("nama").equals(data.nama)
                    || data.kode_jenjang != rsGet1.getInt("kode_jenjang")) {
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
        ProdiObject po = new ProdiObject();
        po.kode = 2;
        po.nama = "Teknik Informatika";
        po.kode_jenjang = 1;

        Prodi obj = new Prodi(con);
        obj.insert(po);

        List<ProdiObject> daftar = obj.list();
        if (daftar.size() != 2) {
            throw new Exception("Gagal Proses Insert");
        }
        pass++;
    } catch (Exception e) {
        msg += e.toString() + ";";
    }
    con.close();

    // =========================================================
    // 5) Cek method insert gagal - duplicate key
    // =========================================================
    new TestUtil().resetDb();
    con = new Db().createConnection();

    try {
        ProdiObject po = new ProdiObject();
        po.kode = 1;
        po.nama = "DUPLICATE";
        po.kode_jenjang = 1;

        Prodi obj = new Prodi(con);
        obj.insert(po);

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
        ProdiObject po = new ProdiObject();
        po.kode = 1;
        po.nama = "Sistem Informasi UPDATED";
        po.kode_jenjang = 2;

        Prodi obj = new Prodi(con);
        obj.update(po);

        sql = "SELECT * FROM prodi WHERE kode = ?";
        ps = con.prepareStatement(sql);
        ps.setInt(1, po.kode);
        rs = ps.executeQuery();

        if (rs.next()) {
            if (!rs.getString("nama").equals(po.nama)
                    || rs.getInt("kode_jenjang") != po.kode_jenjang) {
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
    // 7) Cek method update gagal - kode tidak ada
    // =========================================================
    new TestUtil().resetDb();
    con = new Db().createConnection();

    try {
        ProdiObject po = new ProdiObject();
        po.kode = 99;
        po.nama = "PRODI_TIDAK_ADA";
        po.kode_jenjang = 1;

        Prodi obj = new Prodi(con);
        obj.update(po);

        sql = "SELECT * FROM prodi WHERE kode = ?";
        ps = con.prepareStatement(sql);
        ps.setInt(1, po.kode);
        rs = ps.executeQuery();

        if (rs.next()) {
            if (!rs.getString("nama").equals(po.nama)) {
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
        Prodi obj = new Prodi(con);
        obj.delete(1);

        sql = "SELECT * FROM prodi WHERE kode = ?";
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
