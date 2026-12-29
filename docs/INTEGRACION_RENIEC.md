# Verificación de identidad con RENIEC

## Estado de la integración

El proyecto deja las variables `RENIEC_API_URL` y `RENIEC_API_TOKEN` como configuración reservada, pero no simula una validación RENIEC ni acepta una respuesta inventada. Antes de conectar el registro se necesita el proveedor concreto y su contrato HTTP (URL, método, autenticación, campos y formato de respuesta).

La consulta oficial de datos de RENIEC no es una API pública gratuita y anónima: RENIEC solicita convenio de suministro de información y publica una tarifa por consulta (la ficha oficial consultada indica S/ 0.40 por consulta para el Web Service de Datos). La modalidad de consulta en línea también está sujeta a autorización y tarifas.

Fuentes oficiales:
- https://www.gob.pe/13549-solicitar-acceso-al-servicio-de-verificacion-de-identidad-de-personas-en-reniec-utilizar-web-service-de-datos
- https://identidad.reniec.gob.pe/es/servicios-en-linea1

## Datos que se deben solicitar al proveedor

Para cumplir el flujo pedido (DNI, fecha de emisión y código de verificación) hay que confirmar que el proveedor soporte expresamente esos tres datos. No debe asumirse que el captcha de una página web es un endpoint de API ni automatizarse el sitio público de consulta.

Una vez elegido el proveedor autorizado, implementar en backend una función que envíe esos campos por HTTPS, mantenga el token únicamente en variables de entorno y normalice la respuesta a `valido`, `nombres`, `apellidos` y `mensaje`. La cuenta no debe crearse hasta recibir una respuesta positiva. Nunca enviar el token al navegador ni registrar el DNI/código completo en logs.
