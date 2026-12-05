(() => {
  const byId = id => id ? document.getElementById(id) : null;
  const setValue = (id, value) => {
    const el = byId(id);
    if (el && value) {
      el.value = value;
      el.dispatchEvent(new Event("change", { bubbles: true }));
    }
  };
  async function reverseGeocode(lat, lon, fields = {}) {
    const url = new URL("https://nominatim.openstreetmap.org/reverse");
    url.search = new URLSearchParams({format:"jsonv2",lat:String(lat),lon:String(lon),zoom:"14",addressdetails:"1","accept-language":"es"}).toString();
    const response = await fetch(url.toString(), {headers:{"Accept":"application/json"},signal:AbortSignal.timeout(10000)});
    if (!response.ok) throw new Error("No se pudo interpretar la dirección de esta ubicación.");
    const data = await response.json(), a = data.address || {};
    const departamento = a.state || a.region || a.department || "";
    const provincia = a.county || a.state_district || a.province || "";
    const ciudad = a.city || a.town || a.village || a.municipality || a.hamlet || provincia || departamento;
    const distrito = a.city_district || a.suburb || a.quarter || a.neighbourhood || a.village || a.city_district || "";
    setValue(fields.departamento, departamento);
    setValue(fields.provincia, provincia || ciudad);
    setValue(fields.ciudad, ciudad);
    setValue(fields.distrito, distrito);
    if (fields.direccion && data.name) setValue(fields.direccion, data.name);
    return {departamento, provincia:provincia || ciudad, ciudad, distrito, displayName:data.display_name || ""};
  }
  async function locate(options = {}) {
    if (!navigator.geolocation) throw new Error("Tu navegador no permite obtener la ubicación.");
    const position = await new Promise((resolve,reject) => navigator.geolocation.getCurrentPosition(resolve,reject,{enableHighAccuracy:true,timeout:15000,maximumAge:60000}));
    const point = {lat:position.coords.latitude,lng:position.coords.longitude};
    if (options.latitud) setValue(options.latitud,point.lat.toFixed(7));
    if (options.longitud) setValue(options.longitud,point.lng.toFixed(7));
    if (typeof options.onPoint === "function") options.onPoint(point);
    let address = null;
    if (options.fields) {
      try { address = await reverseGeocode(point.lat,point.lng,options.fields); }
      catch(error) { if(options.strictGeocode) throw error; }
    }
    return {point,address};
  }
  window.MarketplaceLocation = {locate,reverseGeocode};
})();
