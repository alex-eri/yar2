<template>
  <v-flex
    class="align-stretch justify-space-between fill-height layout"
    :class="layout"
    elevation="2"
    v-if="cart.length"
    
  >
    <v-flex grow>
      <v-simple-table dense class="overflow-y-auto fill-height">
        <template #default>
          <tr><td><v-list-item class="title">Корзина</v-list-item></td></tr>
          <tr v-for="item in cart" :key="item.id">
            <td width="*">
              <v-list-item dense class="text-wrap">
                {{ item.title }}&nbsp;
                <span dense v-for="(o,i) in item.option" :key="i"> / {{o}} </span>
              </v-list-item>
            </td>
            <td width="1">
              <v-list-item dense>
                <v-btn
                  icon
                  color="error"
                  @click="cartRemove({ item, count: 1 })"
                >
                  <v-icon>mdi-minus</v-icon>
                </v-btn>
                {{ item.count }}
                <v-btn
                  icon
                  color="success"
                  @click="cartAdd({ item, count: 1 })"
                >
                  <v-icon>mdi-plus</v-icon>
                </v-btn>
              </v-list-item>
            </td>
            <td width="1">
              <v-list-item dense>
                =&nbsp;{{
                  Math.floor(item.price * item.count * 100) / 100
                }}&nbsp;<small>{{ currency }}</small>
              </v-list-item>
            </td>
          </tr>
        </template>
      </v-simple-table>
    </v-flex>

    <v-flex shrink class="fixed">
      <v-list class="fill-height d-flex flex-column " min-width="22rem">
        <v-list-item>
          <v-list-item-content class="title"> Итого: </v-list-item-content>
          <v-list-item-action>
            <v-list-item-title class="title">
              =&nbsp;{{ total }}&nbsp;<small>{{ currency }}</small>
            </v-list-item-title>
          </v-list-item-action>
        </v-list-item>
        <v-list-item>
          <v-btn color="primary" block x-large @click="checkout"> Оплатить </v-btn>
        </v-list-item>
        <v-list-item>
          <v-dialog v-model="cleardialog" close-delay="30" width="500"
             class="mt-auto"
            ><template #activator="{ on, attrs }">
              <v-btn block plain v-bind="attrs" v-on="on"
                >Очистить корзину</v-btn
              >
            </template>
            <v-card>
              <v-card-title>Очистить корзину?</v-card-title>
              <v-card-actions>
                <v-spacer />
                <v-btn
                  plain
                  class="px-8"
                  @click="cleardialog = false"
                  color="success"
                  >Нет</v-btn
                >
                <v-btn
                  plain
                  class="px-8"
                  @click="
                    cleardialog = false;
                    cartReset();
                  "
                  color="error"
                  >Да</v-btn
                >
              </v-card-actions>
            </v-card>
          </v-dialog>
        </v-list-item>
      </v-list>
    </v-flex>
  </v-flex>
</template>

<script>
import { mapMutations, mapActions } from "vuex";

export default {
  props: {
    layout: String,
  },

  data() {
    return {
      currency: "₽",
      cleardialog: false,
    };
  },

  computed: {
    cart() {
      return this.$store.state.shop.cart;
    },
    total() {
      return this.cart.reduce(function (a, b) {
        return a + Math.floor(b.price * b.count * 100) / 100;
      }, 0);
    },
  },

  methods: {
    async checkout() {
      await this.cartCheckout()
      this.$router.push('/shop/checkout')
    },
    ...mapActions({
      cartCheckout: "shop/checkout"
    }),
    ...mapMutations({
      cartAdd: "shop/add",
      cartRemove: "shop/remove",
      cartReset: "shop/reset",
    }),
  },
};
</script>
