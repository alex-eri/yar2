import colors from 'vuetify/es5/util/colors'

export default {
  // Disable server-side rendering: https://go.nuxtjs.dev/ssr-mode
  ssr: false,

  // Target: https://go.nuxtjs.dev/config-target
  target: 'static',

  // Global page headers: https://go.nuxtjs.dev/config-head
  head: {
    titleTemplate: '%s - FS:LINE kiosk',
    title: 'FS:line',
    htmlAttrs: {
      lang: 'ru'
    },
    meta: [
      { charset: 'utf-8' },
      { name: 'viewport', content: 'width=device-width, initial-scale=1' },
      { hid: 'description', name: 'description', content: '' }
    ],
    link: [
      { rel: 'icon', type: 'image/x-icon', href: '/logo.svg' }
    ]
  },

  // Global CSS: https://go.nuxtjs.dev/config-css
  css: [
    '@mdi/font/css/materialdesignicons.min.css',
    '~/assets/ckeditor.css',
    'typeface-roboto/index.css'
  ],

  googleFonts: {
    download: true,
    base64: false,
    inject: true,
  },

  // Plugins to run before rendering page: https://go.nuxtjs.dev/config-plugins
  plugins: [
    { src: '~plugins/vuedraggable.js', ssr: false },
    { src: '~plugins/ckeditor.js', ssr: false },
    { src: '~plugins/vue-iframes.js', ssr: false },
    { src: '~/plugins/vue-videojs7.js', mode: 'client'},
    { src: '~/plugins/navigation.js', mode: 'client'},
    { src: '~/plugins/load.js', mode: 'client'},
    { src: '~/plugins/vue-pinch-zoom.js',  mode: 'client'}
    //{ src: '~plugins/vue-image-upload.js', ssr: false },
  ],

  // Auto import components: https://go.nuxtjs.dev/config-components
  components: true,

  // Modules for dev and build (recommended): https://go.nuxtjs.dev/config-modules
  buildModules: [
    // https://go.nuxtjs.dev/vuetify
    '@nuxtjs/google-fonts',
    '@nuxtjs/vuetify',
    
  ],

  // Modules: https://go.nuxtjs.dev/config-modules
  modules: [
    // https://go.nuxtjs.dev/axios
    '@nuxtjs/axios',
    '@nuxtjs/auth-next',
    '@nuxtjs/proxy'
  ],

  // Axios module configuration: https://go.nuxtjs.dev/config-axios
  axios: {
    baseURL: '/'
  },

  proxy: {
    '/api': {
      target: 'http://127.0.0.1:3001',  // Go backend
    },
    '/atm': {
      target: 'http://127.0.0.1:3001',  // Go backend
    },
    '/uploads': {
      target: 'http://127.0.0.1:3001',
    },
    '/upload': {
      target: 'http://127.0.0.1:3001',
    },
    '/video': {
      target: 'http://127.0.0.1:3001',
    },
  },

  // Vuetify module configuration: https://go.nuxtjs.dev/config-vuetify
  vuetify: {
    treeShake: true,
    font: {family: 'Roboto'},
    iconfont: 'mdi',
    defaultAssets: false,
    treeShake: true
  },

  // Build Configuration: https://go.nuxtjs.dev/config-build
  build: {
  },



  // 2021-06-23, https://auth.nuxtjs.org/guide/setup
  // https://auth.nuxtjs.org/schemes/local/
  auth: {
    strategies: {
      local: {
        scheme: 'refresh',

        token: {
          property: 'token',
          global: true,
          // required: true,
          // type: 'Bearer'
          maxAge: 1800,
        },
        refreshToken: {
          property: 'refresh_token',
          maxAge: 60 * 60 * 24 * 30
          // tokenRequired: true,
        },
        user: {
          property: 'user',
          autoFetch: true
        },
        endpoints: {
          login: { url: '/api/auth/login', method: 'post' },
          refresh: { url: '/api/auth/login', method: 'post' },
          user: { url: '/api/auth/user', method: 'get' },
          logout: { url: '/api/auth/logout', method: 'post' },
        }
      }
    },
    redirect: {
      login: '/login',
      logout: '/logout',
      // callback: '/login',
      home: '/admin'
    }
  },

  router: {
    //middleware: ['auth']
  }

}
