(function () {
    'use strict';

    var input = document.getElementById('buscarInput');
    var lista = document.getElementById('sugerencias');
    if (!input || !lista) {
        return;
    }

    var ESPERA_MS = 200;      // espera a que el usuario deje de escribir
    var temporizador = null;
    var peticion = 0;         // numero de la ultima peticion (descarta respuestas viejas)
    var enlaces = [];         // <a> de las sugerencias actuales
    var activo = -1;          // sugerencia marcada con el teclado

    function cerrar() {
        lista.hidden = true;
        lista.textContent = '';
        enlaces = [];
        activo = -1;
        input.setAttribute('aria-expanded', 'false');
        input.removeAttribute('aria-activedescendant');
    }

    function marcar(indice) {
        enlaces.forEach(function (a, i) {
            a.parentNode.classList.toggle('activa', i === indice);
        });
        activo = indice;
        if (indice >= 0) {
            input.setAttribute('aria-activedescendant', enlaces[indice].parentNode.id);
            enlaces[indice].scrollIntoView({block: 'nearest'});
        } else {
            input.removeAttribute('aria-activedescendant');
        }
    }

    function pintar(juegos) {
        lista.textContent = '';
        enlaces = [];
        activo = -1;

        if (!juegos.length) {
            var vacio = document.createElement('li');
            vacio.className = 'sin-resultados';
            vacio.textContent = 'No encontramos juegos con ese nombre';
            lista.appendChild(vacio);
        }

        juegos.forEach(function (j, i) {
            var li = document.createElement('li');
            li.id = 'sugerencia-' + i;
            li.setAttribute('role', 'option');

            var a = document.createElement('a');
            a.href = 'JuegoDetalleController?id=' + encodeURIComponent(Number(j.id));

            var img = document.createElement('img');
            img.src = j.imagen || '';
            img.alt = '';

            var nombre = document.createElement('span');
            nombre.textContent = j.titulo;   // textContent: nunca se interpreta como HTML

            a.appendChild(img);
            a.appendChild(nombre);
            li.appendChild(a);
            lista.appendChild(li);
            enlaces.push(a);
        });

        lista.hidden = false;
        input.setAttribute('aria-expanded', 'true');
    }

    function buscar() {
        var texto = input.value.trim();
        if (!texto) {
            cerrar();
            return;
        }
        var numero = ++peticion;
        fetch('BuscarController?q=' + encodeURIComponent(texto), {headers: {'Accept': 'application/json'}})
            .then(function (r) {
                if (!r.ok) {
                    throw new Error('HTTP ' + r.status);
                }
                return r.json();
            })
            .then(function (juegos) {
                if (numero === peticion) {
                    pintar(juegos);
                }
            })
            .catch(function () {
                if (numero === peticion) {
                    cerrar();
                }
            });
    }

    input.addEventListener('input', function () {
        clearTimeout(temporizador);
        temporizador = setTimeout(buscar, ESPERA_MS);
    });

    input.addEventListener('focus', function () {
        if (input.value.trim() && lista.hidden) {
            buscar();
        }
    });

    input.addEventListener('keydown', function (e) {
        if (e.key === 'Escape') {
            cerrar();
        } else if (e.key === 'ArrowDown' && enlaces.length) {
            e.preventDefault();
            marcar((activo + 1) % enlaces.length);
        } else if (e.key === 'ArrowUp' && enlaces.length) {
            e.preventDefault();
            marcar(activo <= 0 ? enlaces.length - 1 : activo - 1);
        } else if (e.key === 'Enter' && activo >= 0) {
            e.preventDefault();               // va al juego marcado, no a la lista completa
            window.location.href = enlaces[activo].href;
        }
    });

    // Al hacer clic fuera de la barra se cierra la lista.
    document.addEventListener('click', function (e) {
        if (!input.closest('.search-wrap').contains(e.target)) {
            cerrar();
        }
    });
})();
