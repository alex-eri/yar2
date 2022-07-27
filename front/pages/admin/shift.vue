<template>
  <v-card flat>
    <v-card-actions>
      <v-text-field
        v-model="search"
        append-icon="mdi-magnify"
        label="Найти"
        clearable
        solo
        rounded
        hide-details
        dense
      ></v-text-field>
    </v-card-actions>
    <v-data-table
      :headers="headers"
      :items="shift"
      :search="search"
      fixed-header
      :items-per-page="-1"
      hide-default-footer
      single-expand
      show-expand
    >

    <template v-slot:expanded-item="{ headers, item }">
      <td :colspan="headers.length" class="pa-0 ma-0">
          <v-simple-table>

            <tbody>
        <tr><th>Товары</th><th>Цена</th><th>Количество</th></tr>

        <tr
          v-for="g,i in item.goods"
          :key="i"
        >
        
        <td>{{g.title}} {{g.option}}</td>
        <td>{{g.price}}</td>
        <td>× {{g.count}}</td>

        </tr>
        <tr><th>Оплата</th><th>Сумма</th><th></th></tr>
        <tr
          v-for="p,i in item.payments"
          :key="i"
        >

        <td>
          <span v-if='p.type=="cash"'>Наличные</span>
          <span v-if='p.type=="electronicaly"'>Электронно</span>
        </td>
        <td>{{p.ammount}}</td>
        <td>{{p.card}}</td>
        </tr>

</tbody>

        </v-simple-table>

      </td>
    </template>

    <!--
      <template v-slot:[`item.actions`]="{ item }">
        <v-btn icon @click="remove(item)"> <v-icon> mdi-close </v-icon></v-btn>
      </template>
      -->
    </v-data-table>
  </v-card>
</template>

<script>
export default {
  layout: "admin",

  name: "admin-shift",

  data() {
    return {
      search: null,
      headers: [
        { text: "id", value: "id" },
        { text: "Дата", value: "created" },
        { text: "Сумма", value: "debit" },
        { text: "Оплата", value: "credit" },
      ],
      shift: [],
    };
  },

  methods: {
    async remove(item) {

    },
  },

  async fetch() {
    this.shift = await this.$axios.$get("/api/shifts");
  },
};
</script>
