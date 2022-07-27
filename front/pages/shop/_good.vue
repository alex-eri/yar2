<template>
  <v-container
    class="fill-height pa-6 align-stretch justify-space-between"
    id="good-container"
    fluid
  >
    <form @submit.prevent="scansubmit" id="scanform">
      <input id="scaninput" name="scan" _vkenabled="false" autofocus />
    </form>

    <v-row>
      <v-col>
        <div block class="text-h2" v-if="good.title && good.title[0] != ' '">
          {{ good.title }}
        </div>
        <div
          class="text--disabled text-caption"
          v-if="!['category', 'sbis', '1c'].includes(good.good_type)"
        >
          Код: {{ good.code || good.barcode || good.id }}
        </div>

        <v-btn-toggle
          v-model="option"
          @change="optionchange"
          multiple
          background-color="transparent"
          color="primary"
          tile
          :mandatory="good.options.required"
          borderless
          class="d-flex flex-wrap justify-space-start"
        >
          <v-btn
            class="ma-1"
            v-for="(item, i) in good.options.items"
            :key="i"
            :value="item"
          >
            {{ item }}
          </v-btn>
        </v-btn-toggle>

        <div
          v-if="good.description"
          class="text--primary ck-content"
          v-html="good.description"
        ></div>
      </v-col>

      <v-col
        class="good-buttons d-flex flex-column justify-space-between"
        cols="3"
        v-if="!['category', 'sbis', '1c'].includes(good.good_type)"
      >
        <div v-if="['piece', 'weight'].includes(good.good_type)">
          <v-img
            :src="good.icon || '/box.png'"
            height="auto"
            width="100%"
            c-lazy-src="/box.png"
          />
        </div>
        <div v-if="['service'].includes(good.good_type)">
          <v-img
            :src="good.icon || '/service.svg'"
            height="auto"
            width="100%"
            c-lazy-src="/service.svg"
          />
        </div>
      </v-col>
    </v-row>

    <v-row v-if="good.enabled && good.price" class="justify-center mb-6">
      <v-col xs="12" sm="10" md="8" lg="6" class="center">
        <v-btn x-large class="text-h4 px-8 mt-4" block
          >{{ good.price }}&nbsp;{{ currency }}&nbsp;</v-btn
        >
        <v-btn
          dark
          block
          x-large
          class="px-16 mt-4"
          @click.prevent="
            cartAdd({ item: { option: option, ...good }, count: 1 })
          "
          ><v-icon left> mdi-cart-plus </v-icon>Купить</v-btn
        >
      </v-col>
    </v-row>

    <v-flex
      class="goodcategory d-flex flex-wrap flex-row align-content-stretch"
    >
      <template v-for="good in category">
        <v-col xs="1" sm="6" md="4" lg="3" v-if="good.enabled" :key="good.id">
          <v-card
            class="shop-category-item d-flex flex-column"
            :to="'/shop/' + good.id"
            height="100%"
          >
            <v-img
              :src="good.icon"
              v-if="good.icon"
              max-height="100%"
              width="auto"
            />
            <v-img
              v-else-if="['category', 'sbis', '1c'].includes(good.good_type)"
              width="auto"
              contain
              rem-max-height="160"
              src="/folder.png"
            />
            <v-img
              v-else-if="['service'].includes(good.good_type)"
              width="auto"
              contain
              rem-max-height="160"
              src="/service.svg"
            />
            <v-img
              v-else-if="['piece', 'weight'].includes(good.good_type)"
              width="auto"
              contain
              rem-max-height="160"
              src="/box.png"
            />
            <v-spacer />
            <v-card-title class="text-wrap" style="word-break: break-word">{{
              good.title
            }}</v-card-title>

            <v-card-actions
              class="mt-auto"
              v-if="good.options.required && good.price"
              ><v-spacer />
              <div class="text-h6 float-right ma-1">
                {{ good.price }}&nbsp;{{ currency }}
              </div>
            </v-card-actions>
            <v-card-actions
              class="mt-auto"
              v-else-if="good.enabled && good.price"
            >
              <v-btn
                dark
                large
                block
                @click.prevent="cartAdd({ item: good, count: 1 })"
                ><v-icon left> mdi-cart-plus </v-icon>Купить
                <span class="text-h6 float-right">
                  &nbsp;{{ good.price }}&nbsp;{{ currency }}</span
                ></v-btn
              >
            </v-card-actions>
          </v-card>
        </v-col>
      </template>
    </v-flex>
  </v-container>
</template>



<script>
import { mapMutations } from "vuex";

export default {
  data() {
    return {
      search: "",
      //page: {},
      good: {
        option: [],
        options: [],
      },
      option: [],
      category: [],
      currency: "₽",
    };
  },

  layout({ store }) {
    return store.state.frame.frame.layout || "panel_on_bottom";
  },

  methods: {
    async scansubmit(ev) {
      console.log(ev.target["scan"].value);
      let code = ev.target["scan"].value;
      if (code.slice(0, 4) == "9501") {
        let stuff = await this.$axios.$post("/api/barcode/9501", {
          code: code,
        });
        if (stuff.cashier) {
          this.shopSet("cashier", stuff);
        } else if (stuff.seller) {
          this.shopSet("seller", stuff);
        }
      }
    },

    optionchange(v) {
      console.log(v);
      if (!this.good.options.multiple) {
        v = v.slice(-1);
      }
      this.option = v;
    },

    ...mapMutations({
      shopSet: "shop/set",
      cartAdd: "shop/add",
      cartRemove: "shop/remove",
      cartReset: "shop/reset",
      cartCheckout: "shop/checkout",
      goodsUpdate: "shop/addgoods",
    }),
  },

  async asyncData({ params, $vuetify }) {
    const id = params.good;
    return { id };
  },

  async fetch() {
    this.good = this.$store.state.shop.allgoods[this.id]; //await this.$axios.$get("/api/good/" + this.id);

    this.option = this.good.options.default;
    this.category = this.good.children
      .map((id) => this.$store.state.shop.allgoods[id])
      .filter((g) => g);

    if (this.good.good_type == "sbis") {
      let t;
      let goods;

      if (this.good.options && this.good.options.access_token) {
        console.log("good tokens");
        t = this.good.options;
      } else if (this.$store.state.shop.tokens["sbis"]) {
        console.log("global tokens");
        t = this.$store.state.shop.tokens["sbis"];
      } else {
        this.$router.push({
          path: "/auth/sbis",
          query: { good: this.id },
        });
        return;
      }

      console.log(t);

      let config = {
        headers: {
          "X-SBISAccessToken": t.access_token,
        },
        params: {
          noStopList: true,
          pointId: t.options.pointId,
          priceListId: t.options.priceListId,
        },
      };

      try {
        goods = await this.$axios.$get(
          "https://api.sbis.ru/retail/nomenclature/list",
          config
        );
      } catch {
        this.$router.push({
          path: "/auth/sbis",
          query: { good: this.id },
        });
      }
      console.log(goods);

      if (goods) {
        let newgoods = [];

        goods.nomenclatures.forEach((element) => {
          let newgood = {
            price: element.cost,
            enabled: element.published,
            id: `${this.id}.${t.options.priceListId}.${
              element.externalId || element.hierarchicalId
            }`,
            fid: element.externalId,
            code: element.nomNumber,
            title: element.name,
            type: "good",
            description: element.description,
            barcode: element.short_code,
            children: [],
            icon: null,
            options: {
              required: false,
              multiple: true,
              items: [],
            },
          };

          if (element.images) {
            newgood.icon = "https://api.sbis.ru/retail" + element.images[0];
          }

          if (element.isParent) {
            newgood.good_type = "category";
          } else {
            newgood.good_type = "good";
          }

          if (element.hierarchicalId) {
            goods.nomenclatures
              .filter((e) => e.hierarchicalParent == element.hierarchicalId)
              .forEach((ef) => {
                newgood.children.push(
                  `${this.id}.${t.options.priceListId}.${
                    ef.externalId || ef.hierarchicalId
                  }`
                );
              });
          }

          if (!element.hierarchicalParent) {
            this.category.push(newgood);
            console.log("cat", this.category);
          }

          newgoods.push(newgood);
        });
        console.log("newgoods", newgoods);

        this.goodsUpdate(newgoods);
      }
    }
  },
};
</script>

<style scoped>
#scanform {
  position: absolute;
  left: -99999px;
}
</style>