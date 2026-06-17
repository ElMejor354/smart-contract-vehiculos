// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract CertificadoOriginalidad {
    address public perito;

    enum Estado { Solicitado, Emitido }

    struct Certificado {
        string placa;
        string numeroChasis;
        string numeroMotor;
        string marca;
        string modelo;
        address solicitante;
        uint256 fechaEmision;
        Estado estado;
        bool existe;
    }

    mapping(string => Certificado) private certificados;

    event CertificadoSolicitado(string numeroChasis, address solicitante);
    event CertificadoEmitido(string numeroChasis, address perito);

    constructor() {
        perito = msg.sender;
    }

    modifier soloPerito() {
        require(msg.sender == perito, "Solo el perito puede emitir certificados");
        _;
    }

    function solicitarCertificado(
        string memory numeroChasis,
        string memory placa,
        string memory numeroMotor,
        string memory marca,
        string memory modelo
    ) public {
        require(!certificados[numeroChasis].existe, "Ya existe una solicitud para ese chasis");
        certificados[numeroChasis] = Certificado(
            placa, numeroChasis, numeroMotor, marca, modelo,
            msg.sender, 0, Estado.Solicitado, true
        );
        emit CertificadoSolicitado(numeroChasis, msg.sender);
    }

    function emitirCertificado(string memory numeroChasis) public soloPerito {
        require(certificados[numeroChasis].existe, "No existe solicitud para ese chasis");
        require(certificados[numeroChasis].estado == Estado.Solicitado, "El certificado ya fue emitido");
        certificados[numeroChasis].estado = Estado.Emitido;
        certificados[numeroChasis].fechaEmision = block.timestamp;
        emit CertificadoEmitido(numeroChasis, msg.sender);
    }

    function consultarCertificado(string memory numeroChasis)
        public view
        returns (
            string memory placa,
            string memory numeroMotor,
            string memory marca,
            string memory modelo,
            address solicitante,
            uint256 fechaEmision,
            Estado estado
        )
    {
        require(certificados[numeroChasis].existe, "No existe certificado para ese chasis");
        Certificado memory c = certificados[numeroChasis];
        return (c.placa, c.numeroMotor, c.marca, c.modelo, c.solicitante, c.fechaEmision, c.estado);
    }
}
