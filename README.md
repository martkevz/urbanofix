<div align="center">
  <img src="./docs/diagrams/logo-urbanofix.png" alt="UrbanoFix Logo" width="200">
</div>

# UrbanoFix Backend

UrbanoFix es un sistema de gestión de reportes para poder gestionar reportes de daños por parte de la comunidad, siendo posteriormente revisados y solucionados por la municipalidad. Diseñado para gestionar los reportes de manera eficiente, implementando subida de fotos asociadas a cada reporte y proporsionanado observabilidad avanzada mostrando los reportes en el mapa gracias a sus coordenadas geoespaciales.

---

## Características Principales

#### 1. **Gestión de Reportes**
- Los ciudadanos pueden crear reportes con título, descripción y categoría
- Cada reporte captura:
  - **Ubicación geoespacial (Point)** - que son las coordenadas GPS especificas
  - **Zona geográfica (Polygon)** - que representa un área municipal
  - **Severidad** - clasificación en 3 niveles (LOW, MEDIUM, HIGH)
  - **Estado del ciclo de vida de un reporte** - REPORTED → VALIDATED → ASSIGNED → IN_PROGRESS → RESOLVED
  - **Prioridad numérica** - para tener una mejor gestión de los recursos
  - **Metadata** - información adicional en formato JSON (como población estimada, etc.)
- Historial completo de cambios de estado para auditoría
- Notificación a los usuarios sobre cambios en sus reportes (como si resolvió o si están en camino a resolverlo)
- Sistema de reportes duplicados - link a reportes existentes que ya tratan el mismo problema para evitar duplicidad
- Asignación de uno o varios técnicos para la resolución de un reporte ciudadano

#### 2. **Gestión de Fotográfías de los reportes**
- Permite adjuntar múltiples fotos por reporte como evidencia
- Se guarda en Cloudinary:
  - **URL de foto completa** y **thumbnail** (para mayor optimización)
  - **MIME Type** - para validación del formato
  - **Tamaño en bytes** - para controlar el tamaño límite de las fotos
  - **Metadata de foto** - por si hay información extra como con qué dispositivo fue tomada
- Se lleva un rastreo y control de usuario que subió foto y timestamp de cuándo
- Cuenta con un soft delete - las fotos pueden desactivarse sin eliminar datos

#### 3. **Sistema de Categorización y Zonas**
- **Categorías personalizables** - hay diferentes categorias dependiendo de los tipos de daños (si es infraestructura vial, de servicios, etc.)
- **Zonas geográficas** - son los polígonos que dividen a un municipio
- Se hace una asignación automática de la zona a cada reporte dependiendo las coordenadas
- La metadata personalizable por zona (datos extras)

#### 4. **Workflow de la Validación y Asignación a los reportes**
- **Estados por los que pasa un Reporte:**
  - `REPORTED` - cuando un ciudadano lo crea y es aceptado por la app
  - `VALIDATED` - cuando es revisado por equipo municipal y lo aprobó
  - `REJECTED` - rechazado (no procede porque es duplicado, falso, etc.)
  - `NO_PROCEDE` - es una categoría dedicada para reportes sin justificación
  - `ASSIGNED` - cuando es asignado a equipo de trabajo para su resolución
  - `IN_PROGRESS` - cuando el equipo va de camino o ya está trabajando en resolverlo
  - `RESOLVED` - cuando el reporte es completado
  
- **Asignaciones de Equipo** - varios trabajadores pueden ser asignados a un reporte cuando es algo grande (como un poste caído)
- **Comentarios y Comunicación** - el equipo municipal puede comentar y actualizar progreso
- **Cambios guardados** - cada cambio de estado se registra quién, cuándo y por qué se hizo

#### 5. **Sistema de Notificaciones por Email**
- Los ciudadanos reciben notificaciones cuando su reporte:
  - Es validado por la persona encargada de verificarlos
  - Es rechazado porque es falso, no cumple los requisitos o es duplicado
  - Es asignado a un técnico o equipo de técnicos
  - Entra en progreso de resolucioón
  - Es resuelto completamente
- Las notificaciones son con plantillas Thymeleaf personalizadas para cada estado
- Se agrega más información para dar contexto del reporte en cada notificación
- Se proporcionan links directos para ver el estado del reporte

### Capturas ejemplificando algunas de las notificaciones
<div style="display: flex; flex-wrap: wrap; gap: 10px; justify-content: center;">
<img src="./docs/screenshots/report_reported.png"
     alt="Notificación de reporte reportado"
     width="600"
     style="border: 1px solid #eee;
            border-radius: 8px;
            padding: 8px;
            margin-bottom: 15px;
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0, 0.1);
            transition: transform 0.3s ease;">

<img src="./docs/screenshots/report_rejected.png"
     alt="Notificación de reporte rechazado"
     width="600"
     style="border: 1px solid #eee;
            border-radius: 8px;
            padding: 8px;
            margin-bottom: 15px;
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0, 0.1);
            transition: transform 0.3s ease;">

<img src="./docs/screenshots/report_resolved.png"
     alt="Notificación de reporte resuelto"
     width="600"
     style="border: 1px solid #eee;
            border-radius: 8px;
            padding: 8px;
            margin-bottom: 15px;
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0, 0.1);
            transition: transform 0.3s ease;">

</div>

---

#### 6. **Datos Geoespacial**
- Se usa la extensión de **PostGIS** en PostgreSQLpara:
  - Guardado de tipos Point (para ubicaciones) y Polygon (para zonas)
  - Queries geoespaciales - para encontrar reportes en radio específico delimitado
  - Cálculos de distancia entre puntos
  - Validación de ubicaciones dentro de las zonas (ej: una comunidad dentro de un municipio dentro de un departamento)
- Visualización en mapas (Google Maps en frontend)

#### 7. **Auditoría e Historial**
- **ReportHistory** - cada acción se registra:
  - Para siempre saber quién hizo un X cambio o acción
  - Qué se cambió del reporte (estado anterior + nuevo)
  - Cuándo se hizo el último cambio o los últimos cambios (con un timestamp)
  - Por qué se hicieron esos cambios (comentario/razón a forma de justificación)
- Metadatos adicionales que pueden servir para análisis o reportes

#### 8. **Seguridad y Integridad**
- Control de acceso basado en roles (admin, municipalidad, ciudadano)
- Integración con Auth0 para autenticación

---

## Diagrama de Base de Datos

### Modelo Entidad-Relación (ER)

![Diagrama ER - UrbanoFix](./docs/diagrams/diagrama-er.png)

**Entidades principales:**
- **Users** - Ciudadanos, administradores y técnicos municipales
- **Reports** - El centro del sistema, aquí se contiene toda la información del reporte
- **ReportPhotos** - Imagenes asociadas a un reporte
- **Categories** - Categoria para los reportes
- **Zones** - Zonas geográficas de un municipio, departamento, etc. (polígonos)
- **Assignments** - Asignación de qué o cuáles trabajadores son asignado a X reportes
- **Comments** - Comentarios sobre el progreso 
- **ReportHistory** - Auditoría completa de cambios
- **Notifications** - Sistema de alertas por email

---

### Alcance Funcional por Entidad

| Entidad | Responsabilidad | Características |
|---------|-----------------|-----------------|
| **Report** | Es el centro del sistema | Estados, geolocalización, categoría, severidad, prioridad, duplicados |
| **ReportPhotos** | Evidencia visual | URL, thumbnail, MIME type, metadata, auditoría |
| **Zone** | Delimitación de zonas | Polígonos geométricos, metadata |
| **Category** | Categorizar los daños | Tipos de problemas reportables (infraestructura, servicios, etc.) |
| **Assignments** | Asignación de reportes a técnicos | Qué equipo/persona es responsable del reporte |
| **Comments** | Comunicación interna | Equipo municipal comenta sobre progreso o problemas |
| **ReportHistory** | Auditoría completa | Registro de cambios, quién, cuándo, por qué |
| **User** | Actores del sistema | Ciudadanos, revisadores, equipos de trabajo |
| **Notification** | Alertas | Notificación por email basada en estado |

---

## Flujos del Sistema

### Flujo 1: Creación de Reporte (Perspectiva del Ciudadano)

![Flujo Creación - Ciudadano](./docs/diagrams/flujo-ciudadano.jpg)

**Proceso:**
1. Ciudadano abre la aplicación
2. Verifica si está en una sesión activa
3. Visualiza mapa de geolocalización
4. Se recopilan coordenadas automáticas del GPS
5. Usuario elige entre ubicación automática o manual
6. Ingresa título y descripción del reporte
7. Valida campos obligatorios
8. Captura foto(s) de la evidencia
9. Muestra vista previa de fotos
10. Confirma y envía reporte
11. Sistema notifica al encargado municipal

---

### Flujo 2: Gestión de Reportes (Perspectiva del Encargado Municipal)

![Flujo Gestión - Municipal](./docs/diagrams/flujo-municipal.jpg)

**Proceso:**
1. Nuevo reporte ingresa al sistema
2. Encargado recibe notificación
3. Revisa panel de reportes pendientes
4. Toma decisión:
   - **Validar**: Aprueba el reporte como verdadero
   - **Rechazar**: Lo marca como no válido (duplicado, falso, etc.)
5. Si valida:
   - Asigna a técnico/equipo de técnicos
   - Notifica al técnico
   - Técnico recibe asignación
6. Si rechaza:
   - Genera lista de reportes rechazados
   - Selecciona información adicional para histórico
   - Notifica al ciudadano del rechazo
7. Técnico actualiza estado a `IN_PROGRESS` cuando llega
8. Técnico marca como `RESOLVED` cuando completa
9. Sistema consulta si trabajo fue completado
   - Si no → puede reasignar
   - Si sí → notifica al ciudadano
10. Fin: Se registra todo en el historial y auditoría

---

### Estados del Reporte (Máquina de Estados)

```
┌─────────────┐
│  REPORTED   │  ← Ciudadano crea el reporte
└──────┬──────┘
       │
       ├─→ ┌──────────┐
       │   │ VALIDATED│  ← Municipalidad revisa y aprueba
       │   └────┬─────┘
       │        │
       │        └─→ ┌──────────┐
       │            │ ASSIGNED │  ← Asignado a equipo
       │            └────┬─────┘
       │                 │
       │                 └─→ ┌────────────┐
       │                     │ IN_PROGRESS│  ← En ejecución
       │                     └────┬───────┘
       │                          │
       │                          └─→ ┌──────────┐
       │                              │ RESOLVED │  ← Completado
       │                              └──────────┘
       │
       └─→ ┌──────────┐
           │ REJECTED │  ← Rechazado (no procede)
           └──────────┘
```
---
### Casos de Uso Principales

1. **Un ciudadano que reporta un bache o problema X**
   - Se crea un reporte con foto y el sistema asigna zona automáticamente
   - Recibe una notificación cuando municipalidad valida o rechaza su reporte

2. **Equipo municipal que valida reporte**
   - Revisa fotos y descripción para ver que sea real o valido
   - Aprueba o rechaza el reporte
   - El ciudadano recibe email sobre decisión que este tomó

3. **Técnico es asignado a un trabajo X**
   - Los técnicos reciben una asignación
   - Cuando la toma y va en camino a resolverlo, actualiza el estado a IN_PROGRESS
   - El ciudadano ve progreso en tiempo real

4. **Trabajo se completa**
   - El técnico lo marca como RESOLVED
   - El ciudadano recibe notificación de que el problema que reportó se solucionó
   - El historial queda registrado para posible análisis (también historial para el usuario de sus reportes)

---

## Cómo Ejecutar el Proyecto

### Pre-requisitos
- Java 17 o superior
- Docker & Docker Compose
- Maven 3.8+
- Git
---

### Configurar variables de entorno:
- Crear archivo `.env` en la raíz del proyecto
- Configurarlo siguiendo de ejemplo el archivo ".env.example" que se encuentra en la raíz del proyecto


### Instalación Rápida

1. **Clonar el repositorio:**
```bash
git clone https://github.com/martkevz/urbanofix.git
cd gym
```

2. **Configurar variables de entorno:**
   - Crear archivo `.env` en la raíz del proyecto
   - Configurarlo siguiendo de ejemplo el archivo ".env.example" que se encuentra en la raíz del proyecto

3. **Levantar servicios con Docker:**
```bash
cd docker
docker compose --env-file .\.env up -d
```
### Esto va a levantar:

- **PostgreSQL + PostGIS** en puerto 5432
- **Spring Boot API** en puerto 8080
- Acceso a la BD para queries geoespaciales
1. **Acceder a la aplicación:**
- **API:** `http://localhost:8080/`
---

### Tareas a futuro y en desarrollo para el proyecto

- [ ] **Calificación de reportes** - ciudadanos califican la solución y dan retroalimentación de su satisfacción
- [ ] **Estadísticas por zona** - análisis geoespacial de problemas por área
- [ ] **Exportación de reportes** - Permitir exportar CSV/PDF para análisis o reporteria
- [ ] **Notificaciones** - alertas push en tiempo real además de email e integración con WhatsApp
- [ ] **API pública** - para permitir que terceros puedan integrar datos de reportes
- [ ] **Machine Learning** - para predecir de zonas problemáticas
- [ ] **Apartado para técnicos** - dónde los técnicos podrán ver las tareas pendientes y las que tienen asignadas
---
## Stack Técnico

### Backend

- **Java 17+** - Lenguaje de programación
- **Spring Boot 3.x** - Framework principal
- **Spring Security + Auth0** - Autenticación y autorización
- **Spring Data JPA** - ORM y para persistencia

### Base de Datos & GeoEspacial

- **PostgreSQL** - Base de datos principal
- **PostGIS** - Extensión para tipos geométricos (Point, Polygon)

### Almacenamiento & Notificaciones

- **Cloudinary** - ¨Para el almacenamiento de fotos
- **Thymeleaf + JavaMailSender** - Para plantillas y envío de email

### DevOps

- **Docker & Docker Compose** - Para los contenedores
- **Maven** - Como gestor de dependencias