// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * Demuestra:
 * - memory vs storage con struct y arrays
 * - pure y view
 * - require, revert con string y custom errors
 */
contract DemoMemoriaStorageErrores {
    // ===== Custom errors (más baratos que strings)
    error SoloOwner();
    error IndiceFueraDeRango(uint idx, uint len);
    error SaldoInsuficiente(uint solicitado, uint disponible);

    // ===== Estado
    address public owner;
    struct Alumno {
        string nombre;
        uint puntos;
    }
    Alumno[] public alumnos;                 // array dinámico en STORAGE
    mapping(address => uint) private balances;

    constructor() {
        owner = msg.sender;
    }

    // ===== PURE y VIEW
    function suma(uint a, uint b) external pure returns (uint) {
        // PURE: no lee ni escribe estado
        return a + b;
    }

    function saldoDe(address usuario) external view returns (uint) {
        // VIEW: lee estado, no lo modifica
        return balances[usuario];
    }

    // ===== memory vs storage
    function agregarAlumno(string calldata nombre, uint puntos) external returns (uint idx) {
        // Creamos un struct en MEMORY y lo empujamos al array de STORAGE
        Alumno memory a = Alumno({ nombre: nombre, puntos: puntos });
        alumnos.push(a);
        idx = alumnos.length - 1;
    }

    function cambiarNombreStorage(uint idx, string calldata nuevo) external {
        // STORAGE: referencia directa; los cambios PERSISTEN
        if (idx >= alumnos.length) revert IndiceFueraDeRango(idx, alumnos.length);
        Alumno storage ref = alumnos[idx];
        ref.nombre = nuevo;
    }

    function simularCambioNombreMemory(uint idx, string calldata nuevo) external view returns (string memory) {
        // MEMORY: COPIA; los cambios NO persisten
        if (idx >= alumnos.length) revert IndiceFueraDeRango(idx, alumnos.length);
        Alumno memory copia = alumnos[idx];
        copia.nombre = nuevo; // solo en memoria
        return copia.nombre;  // el array original sigue igual
    }

    // ===== Validaciones y errores
    function depositar(uint monto) external {
        require(monto > 0, "monto debe ser > 0"); // require con mensaje
        balances[msg.sender] += monto;
    }

    function retirar(uint monto) external {
        // Si no hay saldo, lanzamos CUSTOM ERROR (mas barato que string)
        uint disponible = balances[msg.sender];
        if (monto == 0) revert("monto debe ser > 0"); // ejemplo de revert con string
        if (disponible < monto) revert SaldoInsuficiente(monto, disponible);
        balances[msg.sender] = disponible - monto;
    }

    function borrarAlumnoSoloOwner(uint idx) external {
        if (msg.sender != owner) revert SoloOwner(); // custom error
        if (idx >= alumnos.length) revert IndiceFueraDeRango(idx, alumnos.length);
        delete alumnos[idx]; // deja el hueco (length no cambia)
    }

    function forzarRevert(string calldata motivo) external pure {
        revert(motivo); // ejemplo de revert manual con string arbitrario
    }
}
