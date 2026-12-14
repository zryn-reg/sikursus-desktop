package model;

public class User {

    private final int idUser;
    private final String username;
    private final String role;
    private final boolean aktif;

    // data profil (tambahan fitur Profil) - boleh kosong
    private String namaLengkap = "";
    private String email = "";
    private String noHp = "";

    public User(int idUser, String username, String role, boolean aktif) {
        this.idUser = idUser;
        this.username = username;
        this.role = role;
        this.aktif = aktif;
    }

    public int getIdUser() {
        return idUser;
    }

    public String getUsername() {
        return username;
    }

    public String getRole() {
        return role;
    }

    public boolean isAktif() {
        return aktif;
    }

    public boolean isAdmin() {
        return "ADMIN".equalsIgnoreCase(role);
    }

    public String getNamaLengkap() {
        return namaLengkap;
    }

    public void setNamaLengkap(String namaLengkap) {
        this.namaLengkap = namaLengkap == null ? "" : namaLengkap;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email == null ? "" : email;
    }

    public String getNoHp() {
        return noHp;
    }

    public void setNoHp(String noHp) {
        this.noHp = noHp == null ? "" : noHp;
    }

    /** Nama yang ditampilkan di dashboard: nama lengkap, atau username kalau belum diisi. */
    public String getNamaTampil() {
        return namaLengkap.trim().isEmpty() ? username : namaLengkap;
    }
}
