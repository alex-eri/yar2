<template>


<v-container class="d-flex flex-wrap pa-0 ma-0" id="iframecontainer" fluid fill-height>

<vue-iframe :src=content.url @load="onLoad"
    name="main-frame" id="main-frame"
  />

</v-container>

</template>


<script>

  export default {
    components: {
	},
    props: ['page','content'],
    data () {
      return {
        win: null
      }
    },
    fetch() {

    },

    mounted: function() {

    },

    beforeDestroy: function() {
        this.$root.pageupdown = null;
    },

    methods:{

      up:function() {
        this.win.scrollBy(0,-this.win.outerHeight*.90);
      },

      down:function() {
        this.win.scrollBy(0,this.win.outerHeight*.90);
      },

    onscreen(event) {
        console.log('iframe event')
        console.log(event)
        document.dispatchEvent(event)

    },

    onLoad(frame) {
      this.doc = frame.contentDocument
      this.win = frame.contentWindow

        this.$root.pageupdown = {
            up: this.up,
            down: this.down
        }

      var eventlist = 'click dblclick \
                    blur focus focusin focusout \
                    keydown keypress keyup \
                    mousedown mouseenter mouseleave mousemove mouseover mouseout mouseup mousemove \
                    touchstart touchend touchcancel touchleave touchmove';
        let options = {
            capture:true,
            passive:true
        }
        let self=this

this.doc.addEventListener("focus",  self.onscreen, options)


        // this.doc.addEventListener("mousedown",  self.onscreen, options)
        // this.doc.addEventListener("click",   self.onscreen, options )
        // this.doc.addEventListener("wheel", self.onscreen, options)
        // this.doc.addEventListener("scroll", self.onscreen, options)
      console.log("iframe")              
      console.log(frame)
    }
    }

  }
</script>