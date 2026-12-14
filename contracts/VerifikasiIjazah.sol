// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title VerifikasiIjazah
 * @dev Smart Contract untuk Penerbitan, Pencabutan, dan Verifikasi Ijazah Digital
 *      Proyek Akhir UAS Mata Kuliah Blockchain - S1 Sistem Informasi UPS Tegal
 */
contract VerifikasiIjazah {
    address public adminKampus;
    bool private locked;

    struct Ijazah {
        string nomorIjazah;
        string namaMahasiswa;
        string nim;
        string programStudi;
        string ipfsCID;
        uint256 tanggalTerbit;
        bool isValid;
    }

    mapping(string => Ijazah) private dataIjazah;
    string[] private daftarNomorIjazah;

    event IjazahDiterbitkan(
        string indexed nomorIjazah,
        string namaMahasiswa,
        string nim,
        string ipfsCID,
        uint256 tanggalTerbit
    );

    event IjazahDicabut(
        string indexed nomorIjazah,
        uint256 waktuCabut
    );

    modifier onlyAdmin() {
        require(msg.sender == adminKampus, "Akses ditolak: Hanya Admin Kampus yang diizinkan!");
        _;
    }

    modifier noReentrancy() {
        require(!locked, "Terdeteksi panggilan berulang (Reentrancy)!");
        locked = true;
        _;
        locked = false;
    }

    constructor() {
        adminKampus = msg.sender;
    }

    /**
     * @dev Menerbitkan ijazah baru ke blockchain (Checks-Effects-Interactions Pattern)
     */
    function terbitkanIjazah(
        string memory _nomorIjazah,
        string memory _namaMahasiswa,
        string memory _nim,
        string memory _programStudi,
        string memory _ipfsCID
    ) public onlyAdmin noReentrancy {
        // 1. CHECKS
        require(bytes(_nomorIjazah).length > 0, "Nomor ijazah tidak boleh kosong");
        require(bytes(_namaMahasiswa).length > 0, "Nama mahasiswa tidak boleh kosong");
        require(bytes(_nim).length > 0, "NIM tidak boleh kosong");
        require(bytes(_ipfsCID).length > 0, "CID IPFS tidak boleh kosong");
        require(bytes(dataIjazah[_nomorIjazah].nomorIjazah).length == 0, "Nomor ijazah sudah terdaftar!");

        // 2. EFFECTS
        dataIjazah[_nomorIjazah] = Ijazah({
            nomorIjazah: _nomorIjazah,
            namaMahasiswa: _namaMahasiswa,
            nim: _nim,
            programStudi: _programStudi,
            ipfsCID: _ipfsCID,
            tanggalTerbit: block.timestamp,
            isValid: true
        });

        daftarNomorIjazah.push(_nomorIjazah);

        // 3. INTERACTIONS (Event Logging)
        emit IjazahDiterbitkan(_nomorIjazah, _namaMahasiswa, _nim, _ipfsCID, block.timestamp);
    }

    /**
     * @dev Mencabut status keabsahan ijazah jika terjadi kesalahan atau pelanggaran akademik
     */
    function cabutIjazah(string memory _nomorIjazah) public onlyAdmin noReentrancy {
        require(bytes(dataIjazah[_nomorIjazah].nomorIjazah).length > 0, "Data ijazah tidak ditemukan!");
        require(dataIjazah[_nomorIjazah].isValid, "Ijazah sudah dalam status dicabut!");

        dataIjazah[_nomorIjazah].isValid = false;

        emit IjazahDicabut(_nomorIjazah, block.timestamp);
    }

    /**
     * @dev Memverifikasi keaslian data ijazah secara publik
     */
    function cekIjazah(string memory _nomorIjazah)
        public
        view
        returns (
            string memory namaMahasiswa,
            string memory nim,
            string memory programStudi,
            string memory ipfsCID,
            uint256 tanggalTerbit,
            bool isValid
        )
    {
        Ijazah memory ijz = dataIjazah[_nomorIjazah];
        require(bytes(ijz.nomorIjazah).length > 0, "Data ijazah tidak ditemukan di Blockchain!");

        return (
            ijz.namaMahasiswa,
            ijz.nim,
            ijz.programStudi,
            ijz.ipfsCID,
            ijz.tanggalTerbit,
            ijz.isValid
        );
    }

    /**
     * @dev Mendapatkan total keseluruhan ijazah yang pernah diterbitkan
     */
    function getTotalIjazah() public view returns (uint256) {
        return daftarNomorIjazah.length;
    }
}
