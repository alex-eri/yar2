

export default async function ( {store, route, $axios, $vuetify, app, redirect} ) {


  window.devicePixelRatio = 2;

  try {

    const hid = route.query.hid || store.state.frame.frame.id

    var devices = await $axios.$get("/api/peripherals", { params: { hid: hid } })
    store.commit('peripheral/set', devices)

    store.dispatch('shop/load', app.router)
    var frame = await $axios.$get('/api/frame/'+hid)

    console.log('load')

    if (frame.theme == 'dark') $vuetify.theme.isDark = true

    store.commit('frame/reset', frame)

    var css = frame.extra_css,
      head = document.head || document.getElementsByTagName("head")[0],
      style = document.getElementById("kiosk_extra_css");
    if (!style) {
      style = document.createElement("style");
      head.appendChild(style);
    }
    style.type = "text/css";
    style.id = "kiosk_extra_css";

    let cssnode = document.createTextNode(css);
    style.replaceChildren(cssnode);
  } catch {
    window.location = '/admin/'
  }

}