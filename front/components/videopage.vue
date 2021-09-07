
<template>
<v-container :style="content.style" class="ma-0 pa-0 simplepagecontainer" fill-height fluid >
<div class="ma-0 pa-0 fill-height" style="position:absolute;width:100%;z-index:200"
  @mousemove="hidecontrols"
  @click="onmouse($event)"
  >

    <video-player ref="videopagePlayer"
                  class="fill-height" 
                  :options="playerOptions"
                  
                  @ready="onPlayerReady($event)"
                  @ended="onPlayerEnded($event)"
                  >
    </video-player>
</div>

<v-row
      class="d-flex flex-wrap justify-space-around align-center fill-height ma-0 pa-0 " 
      flat
      tile
      style="z-index:201"
      v-if="pages.length>0"
    >
    
  <v-col
        v-for="p in pages"
        :key="p.id"
        class="pa-8"
        flat
        
      ><NuxtLink class="text-decoration-none" :to="'/'+p.id" style="z-index:201">
      <center>
<v-sheet
rounded=xl
elevation=4
width="128" height="128"
 class="overflow-hidden d-flex align-center justify-center"
>
      <v-img
      :src=p.icon
      aspect-ratio="1"
        v-if="p.icon"
    >


    </v-img>
    
    <v-icon v-else  x-large class="align-self-center">mdi-file-document
    </v-icon>
    
    </v-sheet>

    <h3 class="mt-6">{{p.title}}</h3>
</center> 
</NuxtLink>
  </v-col>
   
  </v-row>
</v-container>

</template>


<style>
.simplepagecontainer {
 min-height: 100%; 
}
</style>


<script>



  export default {

    props: ['page','content'],
    data () {
      return {
         pages: [],
            current:0,
            //player: null,
            controls_timeout: null,
            playerOptions: {
                fill: true,
                autoplay: true,
                controls: true,
                //muted: true,
                //fluid:true,
                controlBar: {
                  timeDivider: true,
                  durationDisplay: true
                }
              },
        zoom: 'calc(100% - 0px)'
      }
    },
    async fetch() {
        var pages = [];
        for (var n of this.content.pages) {
            var p = await this.$axios.$get('/api/page/'+n)
            pages.push(p)
        }
        this.pages = pages;

    },



    computed: {
        player: function() {
                return this.$refs['videopagePlayer'].player
        },
        player_length: function() {
                return this.content.urls.length
        }

    },

    mounted: function() {
        this.$root.pageupdown = {
            up: this.prev,
            down: this.next
        }
    },
    beforeDestroy: function() {
        this.$root.pageupdown = null;
    },

    methods:{

        next: function() {

            this.current=(this.current+1)%this.player_length
            this.onPlayerReady(this.player)
        },

        prev: function() {

            this.current=(this.player_length+this.current-1)%this.player_length
            this.onPlayerReady(this.player)
        },


    onmouse: function( $event ) {
      if (this.player.muted()){
        $event.preventDefault()
        this.player.muted(false)
      }
        this.hidecontrols()
    },
    hidecontrols: function(){
    
        let self = this
        var player= this.player

        if (self.player) {
          console.log(this.player)
          self.player.controlBar.el_.style.visibility = "visible";
          if (self.controls_timeout != null) {
              clearTimeout(self.controls_timeout);
          } 
          self.controls_timeout = setTimeout(function(){
              player.controlBar.el_.style.visibility = "hidden";
          }, 5000);
        }
    },


    onPlayerReady: function (player) {

      //const player = this.$refs[player_id][0].player
      
      const video = {
        withCredentials: false,
        type: 'application/x-mpegurl',
        src: this.content.urls[this.current].url
      }
      //player.reset() // in IE11 (mode IE10) direct usage of src() when <src> is already set, generated errors,
      player.src(video)
      // this.player.load()
      //player.muted(true)

      player.play()
      setTimeout(this.hidecontrols,1000)
    },
    onPlayerEnded:function (player) {
        this.next()
    },

    }

  }
</script>