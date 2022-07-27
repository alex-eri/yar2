<template>
  <v-row class="align-center justify-center fill-height">
    <v-col md="6" lg="4" sm="10" class="fill-height">
      <v-card
        v-if="frame"
        :elevation="$vuetify.breakpoint.xsOnly ? 0 : 4"
        class="mt-10 mb-10"
      >
        <iframe
          :src="frame"
          seamless
          name="auth_frame"
          height="720"
          width="100%"
          frameborder="no"
          id="auth_frame"
        />
      </v-card>

      <v-card v-if="salesPoints">
        <v-list flat v-if="!point">
          <v-subheader>Точка продаж</v-subheader>
          <v-list-item-group v-model="point" @change="point_selected(point)">
            <template v-for="(item, index) in salesPoints">
              <v-list-item :key="index" :value="item">
                <v-list-item-content>
                  <v-list-item-title v-text="item.name" />
                  <v-list-item-subtitle v-text="item.address" />
                </v-list-item-content>
              </v-list-item>
            </template>
          </v-list-item-group>
        </v-list>

        <v-list flat v-if="point && !price">
          <v-subheader>Прайс лист</v-subheader>
          <v-list-item-group v-model="price" @change="price_selected(price)">
            <template v-for="(item, index) in priceLists">
              <v-list-item :key="index" :value="item">
                <v-list-item-content>
                  <v-list-item-title v-text="item.name" />
                </v-list-item-content>
              </v-list-item>
            </template>
          </v-list-item-group>
        </v-list>
      </v-card> </v-col
  ></v-row>
</template>

<script>
import { mapMutations } from "vuex";
import { mapActions } from "vuex";

export default {
  layout({ store }) {
    return store.state.frame.frame.layout || "panel_on_bottom";
  },
  data() {
    return {
      pkey: "Y4TYSTZKURU1BUMYU0BWXNWT",
      appid: "1611947856146010",
      redir: `${window.location.protocol}//${window.location.host}${window.location.pathname}`,
      frame: null,
      access_token: "",
      salesPoints: [],
      priceLists: [],
      price: null,
      point: null,
      products: [],
    };
  },

  async asyncData({ params, route}){
      return {
        good: route.query.good,
        back: route.query.redir || '/shop/'+route.query.good
      }
  },

  methods: {
    async point_selected(point) {
      if (point) {
        console.log("prices", point.prices);

        let now = new Date();
        let pls = await this.$axios.$get(
          "https://api.sbis.ru/retail/nomenclature/price-list",
          {
            headers: {
              "X-SBISAccessToken": self.access_token,
            },
            params: {
              pointId: point.id,
              actualDate: `${now.getDay().toString().padStart(2, "0")}.${now
                .getMonth()
                .toString()
                .padStart(2, "0")}.${now.getFullYear()}`,
            },
          }
        );

        if (pls.priceLists) this.priceLists = pls.priceLists;
      }
    },
    async price_selected(price) {
      if (price) {

        let v =  {
            access_token: this.access_token,
            options: {
              pointId: this.point.id,
              priceListId: price.id,
            }
        }

        this.setToken({
          name: "sbis",
          value: v,
        }); //TODO remove

        await this.$axios.$post('/api/saveoptions/'+this.good, {options: v})

        this.$router.go(-1);
      }
    },
    ...mapMutations({
      setToken: "shop/setToken",
    }),
  },

  fetch() {
    console.log(this.redir);
    console.log(this.$route.query);

    let self = this;

    async function get_salepoint() {
      let config = {
        headers: {
          "X-SBISAccessToken": self.access_token,
        },
        params: {
          withPrices: true,
        },
      };
      self.salesPoints = (
        await self.$axios.$get("https://api.sbis.ru/retail/point/list?", config)
      ).salesPoints;
      if (self.salesPoints && self.salesPoints.length == 1) {
        self.point = self.salesPoints[0];
        self.point_selected(self.point);
      }
    }

    if (window.location.hash.search("access_token") > 0) {
      console.log("frame");
      console.log(window.location);
      this.access_token = window.location.hash.split("=")[1];
      window.parent.postMessage(
        { access_token: this.access_token },
        window.location.origin
      );
    } else {
      window.addEventListener(
        "message",
        (event) => {
          console.log("event");
          console.log(event);
          if (event.type == "message" && event.data.access_token) {
            self.access_token = event.data.access_token;
            self.frame = null;
            get_salepoint();
          }
        },
        false
      );
      this.frame = `https://online.sbis.ru/oauth/api/token?client_id=${this.appid}&client_secret=${this.pkey}&redirect_uri=${this.redir}`;
    }
  },
};
</script>