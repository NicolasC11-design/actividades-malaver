import { Gift } from "./Clases.js";


let idGiftUpdate = null;
let datos = [
{
    id: 1,
    gift: "Spotify Premium",
    tipo: "Suscripción",
    tiempo: "1 mes",
    precio: 150,
    imagen: "img"
}
];


const cuerpoTabla = document.querySelector("#cuerpo-tabla");
const myModal = new bootstrap.Modal(document.getElementById("modal-gift"));

const cargarTabla = () => {
    cuerpoTabla.innerHTML = "";

    datos.map((item) => {
        const fila = document.createElement("tr");

        fila.innerHTML = `
            <td>${item.gift}</td>
            <td>${item.tipo}</td>
            <td>${item.tiempo}</td>
            <td>$${item.precio}</td>
            <td>
                <button class="btn btn-warning me-2" onclick="window.MostrarModal(${item.id})">
                    <i class="fas fa-pencil-alt"></i>
                </button>
                <button class="btn btn-danger" onclick="window.BorrarGift(${item.id})">
                    <i class="fas fa-times"></i>
                </button>
            </td>
        `;

        cuerpoTabla.appendChild(fila);
    });
};
cargarTabla();

// DELETE
window.BorrarGift = (id) => {
    const index = datos.findIndex(item => item.id === id);

    if (confirm(`¿Eliminar ${datos[index].gift}?`)) {
        datos.splice(index, 1);
        cargarTabla();
    }
};

// CREATE
const formAgregar = document.querySelector("#form-gift");
formAgregar.addEventListener("submit", agregarGift);
const btnLimpiar = document.querySelector("#btn-limpiar");
btnLimpiar.addEventListener("click", () => {
    formAgregar.reset();
});

function agregarGift(e) {
    e.preventDefault();

    const id = datos.at(-1).id + 1;

    const gift = document.querySelector("#gift").value;
    const tipo = document.querySelector("#tipo").value;
    const tiempo = document.querySelector("#tiempo").value;
    const precio = document.querySelector("#precio").value;
    const imagen = document.querySelector("#imagen").value;

    datos.push(new Gift(id, gift, tipo, tiempo, precio, imagen));

    formAgregar.reset();
    cargarTabla();
}

// UPDATE — PARTE 1
window.MostrarModal = (id) => {
    idGiftUpdate = id;

    const index = datos.findIndex(item => item.id === id);

    document.querySelector("#gift-modal").value = datos[index].gift;
    document.querySelector("#tipo-modal").value = datos[index].tipo;
    document.querySelector("#tiempo-modal").value = datos[index].tiempo;
    document.querySelector("#precio-modal").value = datos[index].precio;
    document.querySelector("#imagen-modal").value = datos[index].imagen;

    myModal.show();
};

// UPDATE — PARTE 2
const formModal = document.querySelector("#form-modal");
formModal.addEventListener("submit", giftUpdate);

function giftUpdate(e) {
    e.preventDefault();

    const index = datos.findIndex(item => item.id === idGiftUpdate);

    datos[index].gift = document.querySelector("#gift-modal").value;
    datos[index].tipo = document.querySelector("#tipo-modal").value;
    datos[index].tiempo = document.querySelector("#tiempo-modal").value;
    datos[index].precio = document.querySelector("#precio-modal").value;
    datos[index].imagen = document.querySelector("#imagen-modal").value;

    cargarTabla();
    myModal.hide();
}



