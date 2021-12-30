<template>
  <v-container
    class="fill-height pa-6 d-flex align-content-space-between"
    id="goodcontainer"
    fluid
  >
    <v-row class=" gooddescription d-flex flex-wrap">
      <v-col
        class="float-left"
        :cols="good.good_type == 'category' ? 1 : 4"
        v-if="good.icon"
      >
        <v-img :src="good.icon" />
      </v-col>
      <v-col>
        <div class="text-h2">
          {{ good.title }}
        </div>
        <div
          class="text--disabled text-caption"
          v-if="good.good_type !== 'category'"
        >
          Код товара: {{ good.code || good.barcode || good.id }}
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
          class="d-flex flex-wrap"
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

        <v-card-text
          class="text--primary ck-content"
          v-html="good.description"
          v-if="good.description"
        >
        </v-card-text>
      </v-col>
    </v-row>

    <v-row
      class="
        goodbuttons
      "
    >
      <v-col>
        <v-card-actions v-if="good.enabled && good.price" class="mt-auto">
          <v-spacer />
          <v-btn x-large class="text-h4 px-8"
            >{{ good.price }}&nbsp;{{ currency }}&nbsp;</v-btn
          >
          &nbsp;

          <v-btn
            dark
            x-large
            class="px-16"
            @click.prevent="
              cartAdd({ item: { option: option, ...good }, count: 1 })
            "
            ><v-icon left> mdi-cart-plus </v-icon>Купить</v-btn
          >
        </v-card-actions>
      </v-col>
    </v-row>
    <v-row
      class="
        goodcategory
        d-flex
        flex-wrap flex-row
        align-content-stretch
        flex-shrink-0 flex-grow-0
      "
      v-if="category.length"
    >
      <v-col
        xs="1"
        sm="6"
        md="4"
        lg="3"
        v-for="good in category"
        :key="good.id"
      >
        <v-card
          class="shop-category-item d-flex flex-column"
          :to="'/shop/' + good.id"
          height="100%"
        >
          <v-img :src="good.icon" v-if="good.icon" />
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
    </v-row>
  </v-container>
</template>



<script>
import { mapMutations } from "vuex";

export default {
  data() {
    return {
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
    optionchange(v) {
      console.log(v);
      if (!this.good.options.multiple) {
        v = v.slice(-1);
      }
      this.option = v;
    },

    ...mapMutations({
      cartAdd: "shop/add",
      cartRemove: "shop/remove",
      cartReset: "shop/reset",
      cartCheckout: "shop/checkout",
    }),
  },

  async asyncData({ params, $vuetify }) {
    console.log($vuetify.breakpoint);
    const id = params.good;
    return { id };
  },

  async fetch() {
    console.log(this.$store);
    //this.page = await this.$axios.$get("/api/page/" + this.id);
    this.good = await this.$axios.$get("/api/good/" + this.id);
    this.option = this.good.options.default;

    this.category = this.good.children
      .map((id) => this.$store.state.shop.allgoods[id])
      .filter((g) => g);
    console.log(this.category);

    //this.category = await this.$axios.$get("/api/goodcategorys", {params:{id:this.id}});
  },
};
</script>