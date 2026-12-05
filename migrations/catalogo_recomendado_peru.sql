-- Catálogo sugerido para Perú: Lima y provincias (Ayacucho, Cajamarca, etc.).
-- Revisar nombres y activar solo los servicios que realmente se ofrecen en cada localidad.
BEGIN;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Gasfitería y saneamiento', 'gasfiteria-y-saneamiento', 'Servicios de gasfitería y saneamiento para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-droplet') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Electricidad', 'electricidad', 'Servicios de electricidad para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-lightning-charge') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Construcción y albañilería', 'construccion-y-albanileria', 'Servicios de construcción y albañilería para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-bricks') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Pintura y acabados', 'pintura-y-acabados', 'Servicios de pintura y acabados para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-brush') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Carpintería y melamina', 'carpinteria-y-melamina', 'Servicios de carpintería y melamina para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-hammer') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Cerrajería y vidriería', 'cerrajeria-y-vidrieria', 'Servicios de cerrajería y vidriería para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-key') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Limpieza y mantenimiento', 'limpieza-y-mantenimiento', 'Servicios de limpieza y mantenimiento para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-stars') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Jardinería y áreas verdes', 'jardineria-y-areas-verdes', 'Servicios de jardinería y áreas verdes para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-flower1') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Refrigeración y climatización', 'refrigeracion-y-climatizacion', 'Servicios de refrigeración y climatización para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-snow') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Electrodomésticos', 'electrodomesticos', 'Servicios de electrodomésticos para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-plug') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Informática y tecnología', 'informatica-y-tecnologia', 'Servicios de informática y tecnología para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-laptop') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Transporte y mudanzas', 'transporte-y-mudanzas', 'Servicios de transporte y mudanzas para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-truck') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Mecánica automotriz', 'mecanica-automotriz', 'Servicios de mecánica automotriz para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-car-front') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Maquinaria pesada y equipos', 'maquinaria-pesada-y-equipos', 'Servicios de maquinaria pesada y equipos para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-truck-front') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Agricultura y ganadería', 'agricultura-y-ganaderia', 'Servicios de agricultura y ganadería para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-tree') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Servicios rurales y agroindustria', 'servicios-rurales-y-agroindustria', 'Servicios de servicios rurales y agroindustria para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-house-gear') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Seguridad electrónica', 'seguridad-electronica', 'Servicios de seguridad electrónica para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-camera-video') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Belleza y cuidado personal', 'belleza-y-cuidado-personal', 'Servicios de belleza y cuidado personal para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-scissors') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Eventos y alimentación', 'eventos-y-alimentacion', 'Servicios de eventos y alimentación para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-cake2') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Educación y apoyo', 'educacion-y-apoyo', 'Servicios de educación y apoyo para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-book') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Cuidado y asistencia', 'cuidado-y-asistencia', 'Servicios de cuidado y asistencia para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-heart-pulse') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Energía solar y telecomunicaciones', 'energia-solar-y-telecomunicaciones', 'Servicios de energía solar y telecomunicaciones para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-sun') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Topografía y servicios técnicos', 'topografia-y-servicios-tecnicos', 'Servicios de topografía y servicios técnicos para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-rulers') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO categorias (nombre, slug, descripcion, activo, icono) VALUES ('Pozo, agua y bombeo', 'pozo-agua-y-bombeo', 'Servicios de pozo, agua y bombeo para hogares, comercios, instituciones y actividades productivas en zonas urbanas y rurales del Perú.', TRUE, 'bi bi-water') ON CONFLICT (slug) DO UPDATE SET descripcion=EXCLUDED.descripcion, icono=EXCLUDED.icono;
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Reparación de fugas de agua', 'Reparación de fugas de agua. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'gasfiteria-y-saneamiento'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Reparación de fugas de agua'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de griferías y sanitarios', 'Instalación de griferías y sanitarios. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'gasfiteria-y-saneamiento'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de griferías y sanitarios'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Destape de desagües', 'Destape de desagües. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'gasfiteria-y-saneamiento'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Destape de desagües'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de termas', 'Instalación de termas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'gasfiteria-y-saneamiento'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de termas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de tanques y bombas de agua', 'Instalación de tanques y bombas de agua. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'gasfiteria-y-saneamiento'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de tanques y bombas de agua'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de cisternas y tanques', 'Mantenimiento de cisternas y tanques. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'gasfiteria-y-saneamiento'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de cisternas y tanques'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de tuberías de agua y desagüe', 'Instalación de tuberías de agua y desagüe. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'gasfiteria-y-saneamiento'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de tuberías de agua y desagüe'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de pozos sépticos y biodigestores', 'Mantenimiento de pozos sépticos y biodigestores. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'gasfiteria-y-saneamiento'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de pozos sépticos y biodigestores'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalaciones eléctricas domiciliarias', 'Instalaciones eléctricas domiciliarias. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'electricidad'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalaciones eléctricas domiciliarias'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Reparación de cortocircuitos', 'Reparación de cortocircuitos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'electricidad'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Reparación de cortocircuitos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de luminarias y tomacorrientes', 'Instalación de luminarias y tomacorrientes. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'electricidad'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de luminarias y tomacorrientes'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de tableros eléctricos', 'Mantenimiento de tableros eléctricos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'electricidad'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de tableros eléctricos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de puesta a tierra', 'Instalación de puesta a tierra. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'electricidad'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de puesta a tierra'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de cámaras y sensores eléctricos', 'Instalación de cámaras y sensores eléctricos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'electricidad'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de cámaras y sensores eléctricos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Cableado de viviendas y locales', 'Cableado de viviendas y locales. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'electricidad'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Cableado de viviendas y locales'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento eléctrico comercial', 'Mantenimiento eléctrico comercial. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'electricidad'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento eléctrico comercial'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Construcción de muros y paredes', 'Construcción de muros y paredes. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'construccion-y-albanileria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Construcción de muros y paredes'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Tarrajeo y enlucido', 'Tarrajeo y enlucido. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'construccion-y-albanileria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Tarrajeo y enlucido'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Enchapado de pisos y paredes', 'Enchapado de pisos y paredes. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'construccion-y-albanileria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Enchapado de pisos y paredes'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Construcción de veredas y sardineles', 'Construcción de veredas y sardineles. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'construccion-y-albanileria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Construcción de veredas y sardineles'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Vaciado de concreto y losas', 'Vaciado de concreto y losas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'construccion-y-albanileria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Vaciado de concreto y losas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Construcción de cercos y muros perimétricos', 'Construcción de cercos y muros perimétricos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'construccion-y-albanileria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Construcción de cercos y muros perimétricos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Reparación de techos y filtraciones', 'Reparación de techos y filtraciones. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'construccion-y-albanileria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Reparación de techos y filtraciones'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Ampliación y remodelación de ambientes', 'Ampliación y remodelación de ambientes. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'construccion-y-albanileria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Ampliación y remodelación de ambientes'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Pintado interior de viviendas', 'Pintado interior de viviendas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'pintura-y-acabados'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Pintado interior de viviendas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Pintado exterior y fachadas', 'Pintado exterior y fachadas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'pintura-y-acabados'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Pintado exterior y fachadas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Empastado y lijado de paredes', 'Empastado y lijado de paredes. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'pintura-y-acabados'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Empastado y lijado de paredes'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Pintura de puertas y ventanas', 'Pintura de puertas y ventanas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'pintura-y-acabados'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Pintura de puertas y ventanas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Pintura de estructuras metálicas', 'Pintura de estructuras metálicas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'pintura-y-acabados'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Pintura de estructuras metálicas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Barnizado y lacado', 'Barnizado y lacado. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'pintura-y-acabados'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Barnizado y lacado'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Impermeabilización de techos', 'Impermeabilización de techos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'pintura-y-acabados'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Impermeabilización de techos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Acabados decorativos y texturizados', 'Acabados decorativos y texturizados. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'pintura-y-acabados'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Acabados decorativos y texturizados'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Fabricación de muebles a medida', 'Fabricación de muebles a medida. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'carpinteria-y-melamina'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Fabricación de muebles a medida'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de muebles de melamina', 'Instalación de muebles de melamina. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'carpinteria-y-melamina'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de muebles de melamina'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Reparación de puertas y ventanas', 'Reparación de puertas y ventanas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'carpinteria-y-melamina'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Reparación de puertas y ventanas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Fabricación de closets y roperos', 'Fabricación de closets y roperos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'carpinteria-y-melamina'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Fabricación de closets y roperos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de muebles de cocina', 'Instalación de muebles de cocina. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'carpinteria-y-melamina'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de muebles de cocina'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Carpintería de madera', 'Carpintería de madera. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'carpinteria-y-melamina'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Carpintería de madera'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de pisos laminados', 'Instalación de pisos laminados. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'carpinteria-y-melamina'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de pisos laminados'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Restauración de muebles', 'Restauración de muebles. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'carpinteria-y-melamina'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Restauración de muebles'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Apertura de puertas y cambio de cerraduras', 'Apertura de puertas y cambio de cerraduras. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'cerrajeria-y-vidrieria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Apertura de puertas y cambio de cerraduras'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de chapas y cerrojos', 'Instalación de chapas y cerrojos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'cerrajeria-y-vidrieria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de chapas y cerrojos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Reparación de rejas y portones', 'Reparación de rejas y portones. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'cerrajeria-y-vidrieria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Reparación de rejas y portones'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Fabricación de estructuras metálicas livianas', 'Fabricación de estructuras metálicas livianas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'cerrajeria-y-vidrieria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Fabricación de estructuras metálicas livianas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de mamparas y ventanas', 'Instalación de mamparas y ventanas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'cerrajeria-y-vidrieria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de mamparas y ventanas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Corte e instalación de vidrios', 'Corte e instalación de vidrios. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'cerrajeria-y-vidrieria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Corte e instalación de vidrios'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de espejos y cristales', 'Instalación de espejos y cristales. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'cerrajeria-y-vidrieria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de espejos y cristales'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de puertas enrollables', 'Mantenimiento de puertas enrollables. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'cerrajeria-y-vidrieria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de puertas enrollables'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Limpieza profunda de viviendas', 'Limpieza profunda de viviendas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'limpieza-y-mantenimiento'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Limpieza profunda de viviendas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Limpieza de oficinas y locales', 'Limpieza de oficinas y locales. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'limpieza-y-mantenimiento'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Limpieza de oficinas y locales'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Limpieza post construcción', 'Limpieza post construcción. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'limpieza-y-mantenimiento'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Limpieza post construcción'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Lavado de muebles y colchones', 'Lavado de muebles y colchones. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'limpieza-y-mantenimiento'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Lavado de muebles y colchones'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Limpieza de cisternas y reservorios', 'Limpieza de cisternas y reservorios. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'limpieza-y-mantenimiento'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Limpieza de cisternas y reservorios'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Desinfección de ambientes', 'Desinfección de ambientes. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'limpieza-y-mantenimiento'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Desinfección de ambientes'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de áreas comunes', 'Mantenimiento de áreas comunes. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'limpieza-y-mantenimiento'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de áreas comunes'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Limpieza de fachadas y ventanas', 'Limpieza de fachadas y ventanas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'limpieza-y-mantenimiento'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Limpieza de fachadas y ventanas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Diseño y mantenimiento de jardines', 'Diseño y mantenimiento de jardines. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'jardineria-y-areas-verdes'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Diseño y mantenimiento de jardines'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Poda de árboles y arbustos', 'Poda de árboles y arbustos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'jardineria-y-areas-verdes'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Poda de árboles y arbustos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de grass natural', 'Instalación de grass natural. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'jardineria-y-areas-verdes'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de grass natural'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de riego por goteo', 'Instalación de riego por goteo. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'jardineria-y-areas-verdes'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de riego por goteo'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de parques y áreas verdes', 'Mantenimiento de parques y áreas verdes. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'jardineria-y-areas-verdes'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de parques y áreas verdes'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Fumigación de jardines', 'Fumigación de jardines. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'jardineria-y-areas-verdes'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Fumigación de jardines'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Producción y mantenimiento de viveros', 'Producción y mantenimiento de viveros. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'jardineria-y-areas-verdes'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Producción y mantenimiento de viveros'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Tala y retiro controlado de árboles', 'Tala y retiro controlado de árboles. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'jardineria-y-areas-verdes'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Tala y retiro controlado de árboles'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de refrigeradoras', 'Mantenimiento de refrigeradoras. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'refrigeracion-y-climatizacion'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de refrigeradoras'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Reparación de congeladoras', 'Reparación de congeladoras. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'refrigeracion-y-climatizacion'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Reparación de congeladoras'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de aire acondicionado', 'Instalación de aire acondicionado. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'refrigeracion-y-climatizacion'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de aire acondicionado'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de aire acondicionado', 'Mantenimiento de aire acondicionado. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'refrigeracion-y-climatizacion'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de aire acondicionado'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Reparación de cámaras frigoríficas', 'Reparación de cámaras frigoríficas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'refrigeracion-y-climatizacion'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Reparación de cámaras frigoríficas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de vitrinas exhibidoras', 'Mantenimiento de vitrinas exhibidoras. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'refrigeracion-y-climatizacion'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de vitrinas exhibidoras'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Carga y detección de fugas de refrigerante', 'Carga y detección de fugas de refrigerante. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'refrigeracion-y-climatizacion'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Carga y detección de fugas de refrigerante'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de ventilación y extractores', 'Instalación de ventilación y extractores. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'refrigeracion-y-climatizacion'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de ventilación y extractores'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Reparación de lavadoras', 'Reparación de lavadoras. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'electrodomesticos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Reparación de lavadoras'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Reparación de cocinas y hornos', 'Reparación de cocinas y hornos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'electrodomesticos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Reparación de cocinas y hornos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Reparación de microondas', 'Reparación de microondas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'electrodomesticos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Reparación de microondas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Reparación de televisores', 'Reparación de televisores. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'electrodomesticos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Reparación de televisores'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de licuadoras y pequeños equipos', 'Mantenimiento de licuadoras y pequeños equipos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'electrodomesticos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de licuadoras y pequeños equipos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Reparación de termas eléctricas', 'Reparación de termas eléctricas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'electrodomesticos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Reparación de termas eléctricas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de campanas extractoras', 'Instalación de campanas extractoras. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'electrodomesticos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de campanas extractoras'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Diagnóstico de electrodomésticos', 'Diagnóstico de electrodomésticos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'electrodomesticos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Diagnóstico de electrodomésticos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de computadoras y laptops', 'Mantenimiento de computadoras y laptops. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'informatica-y-tecnologia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de computadoras y laptops'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de programas y sistemas', 'Instalación de programas y sistemas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'informatica-y-tecnologia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de programas y sistemas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Reparación de impresoras', 'Reparación de impresoras. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'informatica-y-tecnologia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Reparación de impresoras'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Configuración de redes e internet', 'Configuración de redes e internet. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'informatica-y-tecnologia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Configuración de redes e internet'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de cámaras de videovigilancia', 'Instalación de cámaras de videovigilancia. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'informatica-y-tecnologia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de cámaras de videovigilancia'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Soporte técnico a domicilio', 'Soporte técnico a domicilio. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'informatica-y-tecnologia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Soporte técnico a domicilio'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Recuperación y respaldo de información', 'Recuperación y respaldo de información. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'informatica-y-tecnologia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Recuperación y respaldo de información'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de alarmas y control de acceso', 'Instalación de alarmas y control de acceso. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'informatica-y-tecnologia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de alarmas y control de acceso'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mudanza local y provincial', 'Mudanza local y provincial. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'transporte-y-mudanzas'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mudanza local y provincial'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Transporte de carga liviana', 'Transporte de carga liviana. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'transporte-y-mudanzas'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Transporte de carga liviana'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Flete de materiales de construcción', 'Flete de materiales de construcción. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'transporte-y-mudanzas'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Flete de materiales de construcción'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Traslado de muebles y electrodomésticos', 'Traslado de muebles y electrodomésticos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'transporte-y-mudanzas'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Traslado de muebles y electrodomésticos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Transporte de pasajeros privado', 'Transporte de pasajeros privado. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'transporte-y-mudanzas'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Transporte de pasajeros privado'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Reparto y delivery local', 'Reparto y delivery local. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'transporte-y-mudanzas'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Reparto y delivery local'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Alquiler de camioneta con conductor', 'Alquiler de camioneta con conductor. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'transporte-y-mudanzas'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Alquiler de camioneta con conductor'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Traslado interprovincial de encomiendas', 'Traslado interprovincial de encomiendas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'transporte-y-mudanzas'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Traslado interprovincial de encomiendas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento preventivo de vehículos', 'Mantenimiento preventivo de vehículos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'mecanica-automotriz'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento preventivo de vehículos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Diagnóstico electrónico automotriz', 'Diagnóstico electrónico automotriz. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'mecanica-automotriz'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Diagnóstico electrónico automotriz'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Reparación de frenos y suspensión', 'Reparación de frenos y suspensión. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'mecanica-automotriz'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Reparación de frenos y suspensión'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Cambio de aceite y filtros', 'Cambio de aceite y filtros. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'mecanica-automotriz'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Cambio de aceite y filtros'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Reparación de sistema eléctrico automotriz', 'Reparación de sistema eléctrico automotriz. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'mecanica-automotriz'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Reparación de sistema eléctrico automotriz'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Servicio de llantas y neumáticos', 'Servicio de llantas y neumáticos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'mecanica-automotriz'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Servicio de llantas y neumáticos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Auxilio mecánico y batería', 'Auxilio mecánico y batería. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'mecanica-automotriz'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Auxilio mecánico y batería'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de motocicletas y mototaxis', 'Mantenimiento de motocicletas y mototaxis. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'mecanica-automotriz'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de motocicletas y mototaxis'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Alquiler de excavadora con operador', 'Alquiler de excavadora con operador. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'maquinaria-pesada-y-equipos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Alquiler de excavadora con operador'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Alquiler de retroexcavadora', 'Alquiler de retroexcavadora. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'maquinaria-pesada-y-equipos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Alquiler de retroexcavadora'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Alquiler de cargador frontal', 'Alquiler de cargador frontal. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'maquinaria-pesada-y-equipos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Alquiler de cargador frontal'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Alquiler de volquete', 'Alquiler de volquete. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'maquinaria-pesada-y-equipos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Alquiler de volquete'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de maquinaria pesada', 'Mantenimiento de maquinaria pesada. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'maquinaria-pesada-y-equipos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de maquinaria pesada'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Reparación de sistemas hidráulicos', 'Reparación de sistemas hidráulicos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'maquinaria-pesada-y-equipos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Reparación de sistemas hidráulicos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Servicio de tractor agrícola', 'Servicio de tractor agrícola. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'maquinaria-pesada-y-equipos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Servicio de tractor agrícola'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Operación de maquinaria para movimiento de tierras', 'Operación de maquinaria para movimiento de tierras. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'maquinaria-pesada-y-equipos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Operación de maquinaria para movimiento de tierras'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Preparación y arado de terrenos', 'Preparación y arado de terrenos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'agricultura-y-ganaderia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Preparación y arado de terrenos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Alquiler de tractor agrícola', 'Alquiler de tractor agrícola. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'agricultura-y-ganaderia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Alquiler de tractor agrícola'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de riego tecnificado', 'Instalación de riego tecnificado. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'agricultura-y-ganaderia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de riego tecnificado'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de canales de riego', 'Mantenimiento de canales de riego. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'agricultura-y-ganaderia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de canales de riego'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Poda e injerto de frutales', 'Poda e injerto de frutales. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'agricultura-y-ganaderia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Poda e injerto de frutales'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Control de plagas agrícolas', 'Control de plagas agrícolas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'agricultura-y-ganaderia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Control de plagas agrícolas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Servicios de cosecha y postcosecha', 'Servicios de cosecha y postcosecha. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'agricultura-y-ganaderia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Servicios de cosecha y postcosecha'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Asistencia técnica pecuaria', 'Asistencia técnica pecuaria. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'agricultura-y-ganaderia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Asistencia técnica pecuaria'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Construcción de cobertizos y corrales', 'Construcción de cobertizos y corrales. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'servicios-rurales-y-agroindustria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Construcción de cobertizos y corrales'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de cercos para parcelas', 'Instalación de cercos para parcelas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'servicios-rurales-y-agroindustria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de cercos para parcelas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de molinos y equipos agrícolas', 'Mantenimiento de molinos y equipos agrícolas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'servicios-rurales-y-agroindustria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de molinos y equipos agrícolas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de reservorios y geomembranas', 'Instalación de reservorios y geomembranas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'servicios-rurales-y-agroindustria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de reservorios y geomembranas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Procesamiento artesanal de alimentos', 'Procesamiento artesanal de alimentos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'servicios-rurales-y-agroindustria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Procesamiento artesanal de alimentos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de establos y galpones', 'Mantenimiento de establos y galpones. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'servicios-rurales-y-agroindustria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de establos y galpones'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de bebederos y comederos', 'Instalación de bebederos y comederos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'servicios-rurales-y-agroindustria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de bebederos y comederos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Limpieza y descolmatación de canales', 'Limpieza y descolmatación de canales. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'servicios-rurales-y-agroindustria'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Limpieza y descolmatación de canales'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de cámaras CCTV', 'Instalación de cámaras CCTV. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'seguridad-electronica'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de cámaras CCTV'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Configuración de grabadores DVR y NVR', 'Configuración de grabadores DVR y NVR. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'seguridad-electronica'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Configuración de grabadores DVR y NVR'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de alarmas contra intrusión', 'Instalación de alarmas contra intrusión. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'seguridad-electronica'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de alarmas contra intrusión'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de videoporteros', 'Instalación de videoporteros. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'seguridad-electronica'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de videoporteros'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Control de acceso y cerraduras digitales', 'Control de acceso y cerraduras digitales. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'seguridad-electronica'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Control de acceso y cerraduras digitales'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de cercos eléctricos', 'Mantenimiento de cercos eléctricos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'seguridad-electronica'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de cercos eléctricos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de sensores de movimiento', 'Instalación de sensores de movimiento. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'seguridad-electronica'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de sensores de movimiento'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Monitoreo y mantenimiento de sistemas', 'Monitoreo y mantenimiento de sistemas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'seguridad-electronica'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Monitoreo y mantenimiento de sistemas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Corte y peinado a domicilio', 'Corte y peinado a domicilio. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'belleza-y-cuidado-personal'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Corte y peinado a domicilio'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Maquillaje social y eventos', 'Maquillaje social y eventos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'belleza-y-cuidado-personal'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Maquillaje social y eventos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Manicure y pedicure', 'Manicure y pedicure. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'belleza-y-cuidado-personal'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Manicure y pedicure'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Tinte y tratamientos capilares', 'Tinte y tratamientos capilares. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'belleza-y-cuidado-personal'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Tinte y tratamientos capilares'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Barbería a domicilio', 'Barbería a domicilio. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'belleza-y-cuidado-personal'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Barbería a domicilio'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Masajes de relajación no terapéuticos', 'Masajes de relajación no terapéuticos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'belleza-y-cuidado-personal'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Masajes de relajación no terapéuticos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Peinados para novias y quinceañeras', 'Peinados para novias y quinceañeras. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'belleza-y-cuidado-personal'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Peinados para novias y quinceañeras'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Cuidado estético básico', 'Cuidado estético básico. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'belleza-y-cuidado-personal'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Cuidado estético básico'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Servicio de catering', 'Servicio de catering. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'eventos-y-alimentacion'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Servicio de catering'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Preparación de buffet y almuerzos', 'Preparación de buffet y almuerzos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'eventos-y-alimentacion'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Preparación de buffet y almuerzos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mozos y atención de eventos', 'Mozos y atención de eventos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'eventos-y-alimentacion'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mozos y atención de eventos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Decoración de eventos', 'Decoración de eventos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'eventos-y-alimentacion'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Decoración de eventos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Alquiler de toldos y mobiliario', 'Alquiler de toldos y mobiliario. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'eventos-y-alimentacion'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Alquiler de toldos y mobiliario'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Sonido e iluminación para eventos', 'Sonido e iluminación para eventos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'eventos-y-alimentacion'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Sonido e iluminación para eventos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Fotografía y video', 'Fotografía y video. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'eventos-y-alimentacion'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Fotografía y video'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Pastelería y tortas personalizadas', 'Pastelería y tortas personalizadas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'eventos-y-alimentacion'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Pastelería y tortas personalizadas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Clases particulares de matemática', 'Clases particulares de matemática. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'educacion-y-apoyo'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Clases particulares de matemática'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Refuerzo escolar primaria', 'Refuerzo escolar primaria. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'educacion-y-apoyo'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Refuerzo escolar primaria'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Refuerzo escolar secundaria', 'Refuerzo escolar secundaria. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'educacion-y-apoyo'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Refuerzo escolar secundaria'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Clases de inglés', 'Clases de inglés. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'educacion-y-apoyo'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Clases de inglés'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Alfabetización digital', 'Alfabetización digital. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'educacion-y-apoyo'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Alfabetización digital'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Asesoría informática básica', 'Asesoría informática básica. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'educacion-y-apoyo'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Asesoría informática básica'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Talleres de arte y manualidades', 'Talleres de arte y manualidades. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'educacion-y-apoyo'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Talleres de arte y manualidades'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Capacitación técnica y oficios', 'Capacitación técnica y oficios. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'educacion-y-apoyo'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Capacitación técnica y oficios'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Acompañamiento de adultos mayores', 'Acompañamiento de adultos mayores. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'cuidado-y-asistencia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Acompañamiento de adultos mayores'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Cuidado de niños por horas', 'Cuidado de niños por horas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'cuidado-y-asistencia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Cuidado de niños por horas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Paseo y cuidado de mascotas', 'Paseo y cuidado de mascotas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'cuidado-y-asistencia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Paseo y cuidado de mascotas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Baño y peluquería de mascotas', 'Baño y peluquería de mascotas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'cuidado-y-asistencia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Baño y peluquería de mascotas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Limpieza y apoyo doméstico', 'Limpieza y apoyo doméstico. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'cuidado-y-asistencia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Limpieza y apoyo doméstico'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Acompañamiento a citas y trámites', 'Acompañamiento a citas y trámites. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'cuidado-y-asistencia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Acompañamiento a citas y trámites'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Cuidado de mascotas a domicilio', 'Cuidado de mascotas a domicilio. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'cuidado-y-asistencia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Cuidado de mascotas a domicilio'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Apoyo en compras y encargos', 'Apoyo en compras y encargos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'cuidado-y-asistencia'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Apoyo en compras y encargos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de paneles solares domiciliarios', 'Instalación de paneles solares domiciliarios. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'energia-solar-y-telecomunicaciones'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de paneles solares domiciliarios'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de sistemas fotovoltaicos', 'Mantenimiento de sistemas fotovoltaicos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'energia-solar-y-telecomunicaciones'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de sistemas fotovoltaicos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de termas solares', 'Instalación de termas solares. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'energia-solar-y-telecomunicaciones'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de termas solares'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de antenas de internet rural', 'Instalación de antenas de internet rural. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'energia-solar-y-telecomunicaciones'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de antenas de internet rural'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Configuración de enlaces inalámbricos', 'Configuración de enlaces inalámbricos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'energia-solar-y-telecomunicaciones'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Configuración de enlaces inalámbricos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de cableado estructurado', 'Instalación de cableado estructurado. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'energia-solar-y-telecomunicaciones'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de cableado estructurado'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de baterías e inversores', 'Mantenimiento de baterías e inversores. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'energia-solar-y-telecomunicaciones'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de baterías e inversores'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de iluminación solar', 'Instalación de iluminación solar. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'energia-solar-y-telecomunicaciones'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de iluminación solar'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Levantamiento topográfico', 'Levantamiento topográfico. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'topografia-y-servicios-tecnicos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Levantamiento topográfico'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Replanteo de terrenos y obras', 'Replanteo de terrenos y obras. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'topografia-y-servicios-tecnicos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Replanteo de terrenos y obras'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Medición de lotes y parcelas', 'Medición de lotes y parcelas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'topografia-y-servicios-tecnicos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Medición de lotes y parcelas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Elaboración de planos básicos', 'Elaboración de planos básicos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'topografia-y-servicios-tecnicos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Elaboración de planos básicos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Inspección técnica de edificaciones', 'Inspección técnica de edificaciones. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'topografia-y-servicios-tecnicos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Inspección técnica de edificaciones'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Metrados y presupuestos de obra', 'Metrados y presupuestos de obra. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'topografia-y-servicios-tecnicos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Metrados y presupuestos de obra'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Supervisión de trabajos de mantenimiento', 'Supervisión de trabajos de mantenimiento. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'topografia-y-servicios-tecnicos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Supervisión de trabajos de mantenimiento'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Dibujo técnico y CAD', 'Dibujo técnico y CAD. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'topografia-y-servicios-tecnicos'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Dibujo técnico y CAD'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Perforación de pozos tubulares', 'Perforación de pozos tubulares. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'pozo-agua-y-bombeo'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Perforación de pozos tubulares'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de pozos y bombas', 'Mantenimiento de pozos y bombas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'pozo-agua-y-bombeo'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de pozos y bombas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de electrobombas', 'Instalación de electrobombas. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'pozo-agua-y-bombeo'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de electrobombas'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Limpieza y desinfección de pozos', 'Limpieza y desinfección de pozos. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'pozo-agua-y-bombeo'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Limpieza y desinfección de pozos'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de sistemas de cloración', 'Instalación de sistemas de cloración. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'pozo-agua-y-bombeo'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de sistemas de cloración'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Instalación de líneas de conducción', 'Instalación de líneas de conducción. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'pozo-agua-y-bombeo'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Instalación de líneas de conducción'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Mantenimiento de sistemas de agua rural', 'Mantenimiento de sistemas de agua rural. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'pozo-agua-y-bombeo'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Mantenimiento de sistemas de agua rural'));
INSERT INTO servicios (categoria_id, nombre, descripcion, activo)
SELECT c.id, 'Reparación de bombas sumergibles', 'Reparación de bombas sumergibles. Atención en Lima y provincias, sujeto a cobertura del prestador.', TRUE
FROM categorias c
WHERE c.slug = 'pozo-agua-y-bombeo'
AND NOT EXISTS (SELECT 1 FROM servicios s WHERE s.categoria_id=c.id AND lower(s.nombre)=lower('Reparación de bombas sumergibles'));
COMMIT;