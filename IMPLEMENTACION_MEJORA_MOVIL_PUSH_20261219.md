# Chamba – mejora móvil y notificaciones push

## Cambios incluidos

- Cabecera móvil con padding basado en `env(safe-area-inset-top/right/left)` para respetar notch, isla dinámica y barra de estado.
- Navegación inferior translúcida con desenfoque, soporte para zona segura inferior y animación orbital en el icono activo. Se respeta `prefers-reduced-motion`.
- Iconos instalables de Chamba regenerados desde `app/static/img/Chamba_icono.png`.
- Registro de suscripciones Web Push por usuario y dispositivo.
- Botón «Activar notificaciones» en la cabecera móvil y en el menú lateral.
- Envío de notificación push al destinatario cuando se envía un mensaje en el chat. El Service Worker muestra la notificación y abre la conversación al tocarla.

## Migración de base de datos

Ejecutar una vez sobre PostgreSQL:

```bash
psql "$DATABASE_URL" -f migrations/20261219_chamba_push.sql
```

Crea `push_subscriptions`; no modifica usuarios, demandas, contratos ni mensajes.

## Configuración VAPID requerida

Instalar dependencia con `pip install -r requirements.txt` y configurar:

```env
VAPID_PUBLIC_KEY=clave_publica_base64url
VAPID_PRIVATE_KEY=clave_privada_vapid
VAPID_SUBJECT=mailto:soporte@tu-dominio.pe
```

Generar un par VAPID una sola vez con una herramienta compatible con `py-vapid` y guardar ambas claves como secretos del servidor. No regenerarlas en cada despliegue: cambiar las claves invalida las suscripciones existentes. La clave privada nunca debe exponerse al navegador ni incluirse en el repositorio.

## Activación por usuario

1. Publicar Chamba con HTTPS y dominio estable.
2. Iniciar sesión como cliente o prestador desde el navegador compatible.
3. Pulsar el icono de campana con símbolo + y aceptar el permiso del sistema.
4. La suscripción queda asociada a la cuenta y al dispositivo. Cada dispositivo debe activar el permiso por separado.

## Compatibilidad y límites

- Web Push requiere HTTPS (excepto localhost durante desarrollo), permiso explícito y soporte del navegador.
- Android/Chrome y navegadores basados en Chromium son compatibles. En iPhone/iPad se requiere iOS/iPadOS 16.4 o posterior y, para web push, que la web esté añadida a la pantalla de inicio como aplicación web.
- Si el usuario bloquea notificaciones, no instala la PWA o el sistema operativo restringe las alertas, no se puede garantizar la entrega fuera de la aplicación.
- El backend envía push para mensajes nuevos del chat. Las demás alertas del sistema siguen disponibles en el centro de notificaciones dentro de Chamba; se pueden incorporar al mismo mecanismo en una siguiente iteración.
- Para producción se recomienda monitorizar errores de entrega y configurar las claves VAPID como variables secretas del hosting.

## Pruebas recomendadas

1. Probar cabecera y navegación en Android con notch y en iPhone con zona segura.
2. Activar push en dos cuentas/dispositivos distintos.
3. Enviar un mensaje desde cliente a prestador y viceversa con la PWA cerrada.
4. Tocar la notificación y verificar que abre el chat correcto.
5. Revocar permisos desde el sistema y volver a activar.
