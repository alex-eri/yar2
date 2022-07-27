<template>
  <div
    @click="onscreensaver"
    v-if="screensaver"
    id="screensaver"
    style="
      z-index: 9990;
      position: fixed;
      top: 0;
      left: 0;
      bottom: 0;
      right: 0;
      backdrop-filter: blur(4px);
      background-color: rgba(0, 0, 0, 0.5);
    "
  >
    <div
      v-if="screensaver_urls.length > 0"
      class="fill-height"
      style="position: absolute; top: 0; left: 0; width: 100%; height: 100%"
    >
      <video-player
        ref="videopagePlayer"
        class="fill-height"
        :options="playerOptions"
        @ready="onPlayerReady($event)"
        @ended="onPlayerEnded($event)"
      >
      </video-player>
    </div>

    <v-container
      fluid
      class="pa-0 ma-0 align-content-space-around fill-height"
      v-if="touchmebutton"
      id="touchmebutton"
    >
      <v-row v-for="(k, i) in 5" :key="k">
        <v-col>
          <center>
            <v-fab-transition>
              <v-btn
                large
                color="primary"
                class="py-7 px-14"
                v-if="buttonanimation % 5 == i"
                >{{ touchmebutton }}</v-btn
              >
            </v-fab-transition>
          </center>
        </v-col>
      </v-row>
    </v-container>
  </div>
</template>


<script>
import { mapMutations } from "vuex";

export default {
  mounted() {

  },

  destroyed() {
    console.log("screensaver destroyed");
    this.setInterval(null);
  },

  methods: {
    ...mapMutations({
      cartReset: "shop/reset",
      setInterval: "screensaver/setInterval",
    }),

    onscreensaver(event) {
      if (this.hometime > 0 && new Date() - this.screentime > this.hometime) {
        this.screentime = new Date();
        this.$fetch();
        this.cartReset();
        this.$router.push("/");
      } else {
        this.screensaver = false;
      }
    },

    onscreen(event) {
      console.log("onscreen");
      this.onscreensaver();
      this.screensaver = false;
      this.screentime = new Date();
    },

    offscreen() {
      this.buttonanimation = (this.buttonanimation + 1) % 5;
      if (new Date() - this.screentime > this.savetime) {
        console.log('offscreen')
        this.screensaver = true;
        console.log(new Date());
        console.log(this.screentime);
        console.log(new Date() - this.screentime);
      }
    },

    onPlayerReady: function (player) {
      const video = {
        withCredentials: false,
        type: "application/x-mpegurl",
        src: this.screensaver_urls[this.screensaver_current].url,
      };
      player.reset(); // in IE11 (mode IE10) direct usage of src() when <src> is already set, generated errors,
      player.src(video);
      // this.player.load()
      player.play();
    },
    onPlayerEnded: function (player) {
      this.screensaver_current =
        (this.screensaver_current + 1) % this.screensaver_urls.length;
      this.onPlayerReady(player);
    },
  },

  data() {
    return {
      screensaver: false,
      screentime: new Date(),
      interval: window.screensavertimer,
      savetime: 60000,
      hometime: 120000,
      screensaver_urls: [],
      screensaver_current: 0,
      buttonanimation: 0,

      playerOptions: {
        fill: true,
        autoplay: true,
        controls: false,
        //fluid:true,
        controlBar: {
          timeDivider: false,
          durationDisplay: false,
        },
      },
    };
  },

  async fetch() {
    const hid = this.$route.query.hid || this.$store.state.frame.frame.id || 1;

    var frame = await this.$axios.$get("/api/frame/"+hid);
    console.log(frame);

    this.savetime = frame.savetime * 1000;
    this.hometime = frame.hometime * 1000;
    this.touchmebutton = frame.touchmebutton;
    try {
      this.screensaver_urls = (
        await this.$axios.$get("/api/videopage/" + frame.screensaver)
      ).urls;
    } catch {
      this.screensaver_urls = [];
    }
    console.log(this.screensaver_urls);

    if (this.savetime > 0) {
      this.interval = setInterval(this.offscreen, this.savetime / 4);
      this.setInterval(this.interval);
      let options = {
        capture: true,
        passive: true,
      };
      document.addEventListener("mousedown", this.onscreen, options);
      //document.addEventListener("click",   self.onscreen, options )
      document.addEventListener("wheel", this.onscreen, options);
      document.addEventListener("scroll", this.onscreen, options);
      window.addEventListener("message", this.onscreen);
    }

  },
};
</script>
