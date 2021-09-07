<template>

<v-container :id="'page'+page.id" class="pagecontainer ma-0 pa-0" fluid>
  <div 
    @click="onscreensaver"
    v-if=screensaver
    id=screensaver
    style="z-index:9990; position:fixed; top:0; left:0; bottom:0; right:0;backdrop-filter: blur(4px);background-color:rgba(0, 0, 0, .5); ">
    
    <div v-if="screensaver_urls.length>0"
        class="fill-height" style="position:absolute; top:0; left:0; width:100%;height:100%">
      <video-player ref="videopagePlayer" 
        class="fill-height"
        :options="playerOptions"
        @ready="onPlayerReady($event)"
        @ended="onPlayerEnded($event)"
        >
      </video-player>
    </div>

    <v-container fluid class="pa-0 ma-0 align-content-space-around  fill-height" v-if="touchmebutton" id=touchmebutton>
      
      <v-row v-for="(k,i) in 5" :key="k" >
        <v-col >
        <center>
        <v-fab-transition>
        <v-btn large color="primary" class="py-7 px-14"  v-if="buttonanimation%5==i" >{{touchmebutton}}</v-btn>
        </v-fab-transition>
        </center>
        </v-col>
        </v-row>
      
    </v-container>

  </div>


<LazySimplepage v-if=simplepage :page=page :content=simplepage ref=simplepage />
<LazyPdfpage v-if=pdfpage :page=page :content=pdfpage ref=pdfpage />
<LazyIframepage v-if=iframepage :page=page :content=iframepage ref=iframepage />
<LazyGallerypage v-if=gallerypage :page=page :content=gallerypage ref=gallerypage />
<LazyVideopage v-if=videopage :page=page :content=videopage ref=videopage />


<div v-if=nodata>
<h1  class="ma-2 text-h1">404<span class="text-body-1">(page{{id}})</span></h1>
<hr />
<h1 style="float:right;" class="ma-2 text-h2" >FS:Line</h1>
</div>
</v-container>


</template>



<script>
  export default {

      name:'page',
  
   middleware: 'template',

  layout ({store}) {
      return store.state.frame.frame.layout || 'panel_on_bottom'
  },

  mounted() {
    var self=this
    this.$nextTick(() => {
      if (!this.interval)
        if (this.savetime > 0) {
          self.interval = setInterval(this.offscreen, this.savetime/4)
          let options = {
              capture:true,
              passive:true
          }
          //document.addEventListener("mousedown",   self.onscreen, options)
          //document.addEventListener("click",   self.onscreen, options )
          document.addEventListener("wheel", self.onscreen, options)
          document.addEventListener("scroll", self.onscreen, options)
          window.addEventListener("message", self.onscreen)
        }
        // this.bc = new BroadcastChannel('screensaver:event');
        // this.bc.onmessage = self.onscreen
    })
  },


  methods: {

    onscreensaver(event) {
        if ((this.hometime>0) && ( new Date() - this.screentime ) > this.hometime) {
          this.screentime = new Date();
          // window.open(window.location.origin, '_blank').focus();
          // window.open("", '_self').close();
          // console.log('_self')
          // window.close('','_parent','');
          // console.log('_parent')
          // window.open("javascript:window.close('','_parent','');")
          // windoe.open("http://gstatic.com/generate_204")
          this.$router.push('/')
        } else {
          this.screensaver = false;
        }
    },


    onscreen(event) {
      this.onscreensaver()
      this.screensaver = false;
      this.screentime = new Date();
    },

    offscreen() {
      this.buttonanimation=(this.buttonanimation+1)%5;
      if (( new Date() - this.screentime ) > this.savetime) {
        this.screensaver = true;
      }
    },




    onPlayerReady: function (player) {

      
      console.log()

      const video = {
        withCredentials: false,
        type: 'application/x-mpegurl',
        src: this.screensaver_urls[this.screensaver_current].url
      }
      player.reset() // in IE11 (mode IE10) direct usage of src() when <src> is already set, generated errors,
      player.src(video)
      // this.player.load()
      player.play()
    },
    onPlayerEnded: function (player) {
        this.screensaver_current=(this.screensaver_current+1)%this.screensaver_urls.length;
        this.onPlayerReady(player);
    },




  },

  data() {
      return {
        bc:null,
        screensaver: false,
        screentime: new Date(),
        interval: undefined,
        savetime: 60000,
        hometime: 120000,
        screensaver_urls: [],
        screensaver_current: 0,
        buttonanimation:0,

     playerOptions: {
                fill: true,
                autoplay: true,
                controls: false,
                //fluid:true,
                controlBar: {
                  timeDivider: false,
                  durationDisplay: false
                }
              },

        nodata: false,

        page:{
          id: null,
          title: null,
          icon: null,
          type: null
        },
        simplepage: null,

        pdfpage: null,

        iframepage: null,
        gallerypage: null,
        videopage: null,
      };
  },


    async fetch() {
      try {

        this.page = await this.$axios.$get('/api/page/'+this.id)
        var data = await this.$axios.$get('/api/'+this.page.type+'/'+this.id)
        if (data) this[this.page.type] = data
      } catch {
        this.nodata = true
      }

        var frame = await this.$axios.$get('/api/frame/1')
        console.log(frame)

              var css = frame.extra_css,
              head = document.head || document.getElementsByTagName('head')[0],
              
              style = document.getElementById('kiosk_extra_css')
              if (!style) {
                style = document.createElement('style');
                head.appendChild(style);
                }
              style.type = 'text/css';
              style.id = 'kiosk_extra_css'

              let cssnode=  document.createTextNode(css)
                style.replaceChildren(cssnode);
                console.log(style)
            

        this.savetime = frame.savetime*1000
        this.hometime = frame.hometime*1000
        this.touchmebutton = frame.touchmebutton
        try {
          this.screensaver_urls = (await this.$axios.$get('/api/videopage/'+frame.screensaver)).urls
        } catch {
          this.screensaver_urls = []
        }
        console.log(this.screensaver_urls)

    },

    async asyncData({ params }) {
      const id = params.page
      return { id,
      }
    },
  }

</script>
