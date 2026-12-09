# Coquette Estilistas

## Alcance
- Tres salas/centros de belleza, peluquería y estética; nombres, horarios y organización pendientes de confirmar.
- Catálogo de tratamientos presenciales y rutinas cosméticas con productos asociados y suscripciones.
- Tienda online, inventario por centro y registro de ventas presenciales y online.
- Cuenta única, tarjeta de fidelización con código único, descuentos y movimientos de puntos.
- Administración: clientes, empleados, permisos, agenda, ventas, facturas, caja y marketing.
- IA para atención al cliente y creación de contenido social; información real del catálogo, revisión humana de publicaciones, protección de datos y trazabilidad.
- Facturación: validar requisitos legales aplicables antes de emitir facturas reales.

## Agenda MVP
- Una cita puede contener varios tratamientos consecutivos asignados al mismo profesional.
- Máximo online inicial: 240 minutos de ocupación incluyendo preparación; configurable. Reservas superiores únicamente por personal autorizado.
- Intervalo inicial de búsqueda: 15 minutos, configurable.
- Filtrar centros, tratamientos, profesionales cualificados, horarios, bloqueos y citas existentes.
- Guardar instantes UTC y visualizar en zona horaria del centro.
- Reservas mediante transacción: bloquear la fila del profesional con SELECT FOR UPDATE, validar disponibilidad y solapamientos (inicio existente < fin solicitado AND fin existente > inicio solicitado), insertar cita y líneas, confirmar. Todas las vías de escritura y cambios de disponibilidad deben respetar el mismo protocolo de bloqueo; las operaciones sobre varios profesionales deben adquirir bloqueos en orden estable. No confiar solo en comprobaciones del navegador.
- Estados y origen de reserva registrados. No enviar confirmación hasta confirmar transacción.
- Precios y duraciones históricos en las líneas de cita.
- Cabinas/equipos y tratamientos por etapas quedan para una ampliación antes de habilitar servicios que necesiten recursos compartidos.

## Despliegue
- main: desarrollo. master: producción automática en Hostinger.
- La migración 001 requiere una base MySQL nueva y no debe ejecutarse dos veces sin control de versiones.
- Directorio público recomendado: public/. Nunca exponer database/, docs/, app/ ni archivos de configuración. No almacenar credenciales en Git.
- Pendiente: configurar base de datos, migraciones, autenticación, permisos, CSRF, validación, pruebas y API de disponibilidad antes de activar reservas.
