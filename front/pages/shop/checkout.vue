<template>
  <v-container class="fill-height">
    <v-row class="justify-center">
      <v-col cols="12" sm="10" lg="6" xl="4" md="8">
        <v-card>
          <v-simple-table dense class="overflow-y-auto">
            <template #default>
              <tr>
                <th colspan="3">
                  <v-card-title class="text-h5"
                    >Заказ №{{ order.id }}</v-card-title
                  >
                </th>
              </tr>
              <tr v-for="item in order.goods" :key="item.id">
                <td width="*">
                  <v-list-item dense class="text-wrap">
                    {{ item.title }}
                  </v-list-item>
                </td>
                <td width="1">
                  <v-list-item dense>
                    {{ item.price }}×{{ item.count }}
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
          <v-list>
            <v-list-item>
              <v-list-item-title class="text-h4"
                >К оплате:
                <span class="float-right">
                  {{ total }}&nbsp;{{ currency }}
                </span>
              </v-list-item-title>
            </v-list-item>
            <v-list-item>
              <v-list-item-title
                class="text-subtitle-1"
                v-if="paid > 0 && paid < total"
                >Осталось внести:
                <span class="float-right">
                  {{ total - paid }}&nbsp;{{ currency }}
                </span>
              </v-list-item-title>
            </v-list-item>
          </v-list>
          <v-card-actions v-if="hasbank">
            <v-btn block color="primary" x-large to="/shop/acquiring"
              >Оплатить картой</v-btn
            >
          </v-card-actions>
          <v-card-actions v-if="hascash">
            <v-btn block color="primary" x-large to="/shop/cash"
              >Оплатить наличными</v-btn
            >
          </v-card-actions>
          <v-card-actions>
            <v-btn block plain to="/shop/return">Отменить</v-btn>
          </v-card-actions>
        </v-card>
      </v-col>
    </v-row>
  </v-container>
</template>

<script>
function sleep(time) {
  return new Promise((resolve) => setTimeout(resolve, time * 1000));
}

export default {
  data() {
    return {
      currency: "₽",
    };
  },

  fetch() {
    if (this.total - this.paid < 0.01) {
      this.$router.replace("/shop/fiscal");
    }
  },

  computed: {
    paid() {
      return this.$store.state.shop.order.credit;
    },
    hasbank() {
      return this.$store.state.peripheral.hasbank;
    },
    hascash() {
      return this.$store.state.peripheral.hascash;
    },
    
    order() {
      return this.$store.state.shop.order;
    },
    total() {
      return this.$store.state.shop.order.debit;
    },
  },
};
</script>
