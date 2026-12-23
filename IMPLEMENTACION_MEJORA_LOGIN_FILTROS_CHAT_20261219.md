# Chamba – ajustes pendientes incorporados (19/12/2026)

## Cambios
- Login compacto: campos de menor altura, instalación solo con icono y tooltip, registro por iconos Cliente/Proveedor. Se eliminó el texto redundante de registro con Google; se conserva el acceso con Google como método de inicio de sesión.
- Banner de categorías en login, también visible en móviles. Cada categoría puede mostrar una imagen configurada desde Administración > Categorías; si no se configura imagen, se utiliza el ícono de la categoría.
- El modelo `Categoria` incorpora `imagen_url`.
- El logotipo y los iconos de instalación se derivan de `app/static/img/Chamba_icono.png`.
- Chat cliente/proveedor muestra el nombre de la contraparte y el motivo/título de la solicitud en el encabezado.
- Mis oportunidades conserva únicamente los filtros por estado (pestañas).
- Mis solicitudes ahora utiliza pestañas funcionales por estado y elimina el formulario de categoría/fechas.
- Los botones de retorno que mostraban flecha y texto quedan únicamente con el símbolo.

## Migración requerida
Ejecutar `migrations/20261219_categoria_imagen_url.sql` antes de desplegar. Luego, desde Administración > Categorías, registrar una URL HTTPS o una ruta `/static/...` en el campo de imagen.

## Nota sobre Google
Se eliminó el texto/selector duplicado “También puedes registrarte con Google”. Se mantiene el botón “Continuar con Google” como alternativa de autenticación.
