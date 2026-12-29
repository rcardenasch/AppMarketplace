# Configuración del correo de verificación

El registro de clientes y prestadores ahora exige verificar el correo con un OTP de seis dígitos. El código vence a los 10 minutos, permite cinco intentos y tiene un intervalo de 60 segundos entre reenvíos.

Configura estas variables en `.env` (no subas ese archivo al repositorio):

```dotenv
MAIL_SERVER=smtp.gmail.com
MAIL_PORT=587
MAIL_USE_TLS=true
MAIL_USERNAME=tu-cuenta@gmail.com
MAIL_PASSWORD=contraseña-de-aplicación
MAIL_DEFAULT_SENDER=tu-cuenta@gmail.com
```

Para Gmail utiliza una contraseña de aplicación de Google, no la contraseña habitual de la cuenta. Reinicia Flask después de modificar el entorno. El ejemplo `.env.example` contiene los nombres de las variables.
