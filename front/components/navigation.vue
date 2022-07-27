<template>
    <v-container fluid class="pa-0 ma-0 align-content-space-around justify-space-around fill-height">
    
    <v-btn text/>
    
    <v-btn  @click="$router.go(-1)" text >
      <v-icon>mdi-arrow-left</v-icon>
    </v-btn>

    <v-btn :to="{path:'/'}" nuxt text v-longpress="reset">
      <v-icon>mdi-home</v-icon>
    </v-btn>

        <v-btn @click="$router.go(1)"  text >
      <v-icon>mdi-arrow-right</v-icon>
    </v-btn>
    <v-btn text></v-btn>
    <v-btn @click="pageup" text> <v-icon>mdi-chevron-up</v-icon></v-btn>
    <v-btn @click="pagedown" text> <v-icon>mdi-chevron-down</v-icon></v-btn>
    <v-btn v-longpress="function() {$router.push({path:'/shop/menu'})}" text/>

   </v-container>

</template>


<style>

html,body,#app {
  touch-action: pan-x pan-y;
}

main {
  height: 100vh;
}

html {
  overflow: hidden !important;
  scrollbar-width: none;
  -ms-overflow-style: none;
}

html::-webkit-scrollbar {
  width: 0;
  height: 0;
}

.v-main__wrap {
  display:flex;
  padding:0;
  margin: 0;
  width: 100%;
  height: 100%;
  touch-action: manipulation;
  overflow-y: auto !important;
  overflow-x: auto !important;
}
</style>



<script>

export default {

  computed: {




win: function () {
      var main = document.getElementById('main-view');
      return main.children[0]

      var win;
      var frame = document.getElementById('main-frame');
      
      if (frame) {
          win = frame.contentWindow
      }
      else if ( main ){
        win = main.children[0]
      } else {
        win = window
      };
      return win
}


  },





  methods: {

    reset() {
      window.location='/'
    },

    pageup(){

  console.log(this.$router)

      if (this.$root.pageupdown)
        this.$root.pageupdown.up()
      else
        this.win.scrollBy(0,-this.win.clientHeight*.90);
      },
    pagedown(){
      if (this.$root.pageupdown)
        this.$root.pageupdown.down()
      else
        this.win.scrollBy(0,this.win.clientHeight*.90);
      },

  },


}
</script>