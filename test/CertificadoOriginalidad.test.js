const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("CertificadoOriginalidad", function () {
  it("el usuario solicita y el perito emite el certificado", async function () {
    const Contrato = await ethers.getContractFactory("CertificadoOriginalidad");
    const contrato = await Contrato.deploy();

    await contrato.solicitarCertificado("CH123", "ABC123", "MOT999", "Toyota", "Corolla");
    await contrato.emitirCertificado("CH123");

    const datos = await contrato.consultarCertificado("CH123");
    expect(datos.placa).to.equal("ABC123");
    expect(datos.estado).to.equal(1n); // 1 = Emitido
  });

  it("solo el perito puede emitir", async function () {
    const [perito, otro] = await ethers.getSigners();
    const Contrato = await ethers.getContractFactory("CertificadoOriginalidad");
    const contrato = await Contrato.deploy();

    await contrato.solicitarCertificado("CH999", "XYZ789", "MOT111", "Mazda", "3");
    await expect(
      contrato.connect(otro).emitirCertificado("CH999")
    ).to.be.revertedWith("Solo el perito puede emitir certificados");
  });
});
