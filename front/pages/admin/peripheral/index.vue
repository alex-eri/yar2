<template>
  <div>
    <v-card flat>
      <v-card-actions>
        <v-btn @click="shiftaction('openShift')"
          ><v-icon left> mdi-cash-register </v-icon>открыть смену</v-btn
        >
        <v-btn @click="shiftaction('closeShift')"
          ><v-icon left> mdi-close </v-icon>закрыть смену</v-btn
        >
        <!-- <v-btn @click="bankaction('7')"><v-icon left> mdi-bank </v-icon>сверка итогов</v-btn> -->
      </v-card-actions>
      <v-card-actions>
        <v-switch model="toprint" label="Печатать"></v-switch>
      </v-card-actions>
      <v-card-text>
        <v-alert :type="alerttype">{{ alert }} </v-alert></v-card-text
      >
    </v-card>

    <v-card flat>
      <v-card-actions>
        <v-btn class="ma-2 success" icon :to="'/admin/peripheral/new'">
          <v-icon> mdi-plus </v-icon></v-btn
        >

        <!-- <v-text-field
        v-model="search"
        append-icon="mdi-magnify"
        label="Найти"
        clearable
        solo
        rounded
        hide-details
        dense
      ></v-text-field> -->
      </v-card-actions>
      <v-data-table
        :headers="headers"
        :items="peripheral"
        :search="search"
        fixed-header
        :items-per-page="-1"
        hide-default-footer
        item-key="rowid"
      >
        <template v-slot:[`item.type`]="{ item }">
          {{ types[item.type] }}
        </template>
        <template v-slot:[`item.actions`]="{ item }">
          <v-btn icon :to="'/admin/peripheral/' + item.id">
            <v-icon> mdi-pencil </v-icon></v-btn
          >

          <v-btn icon @click="remove(item)">
            <v-icon> mdi-close </v-icon></v-btn
          >
        </template>
      </v-data-table>
    </v-card>
  </div>
</template>

<script>
function sleep(time) {
  return new Promise((resolve) => setTimeout(resolve, time * 1000));
}

export default {
  layout: "admin",

  name: "admin-peripheral",

  data() {
    return {
      search: null,
      toprint: false,
      alert: "",
      alerttype: null,
      types: {
        fiscal: "Онлайн касса",
        acquiring: "Экваринг",
        printer: "Принтер",
      },
      headers: [
        { text: "Киоск", value: "id" },
        { text: "Тип", value: "type" },
        { text: "Драйвер", value: "driver" },
        { text: "Действия", value: "actions" },
      ],
      peripheral: [],
    };
  },

  methods: {
    async shiftaction(action) {
      this.alerttype = "info";
      this.alert = "Формируется отчёт...";
      var task = await this.$axios.$post("/api/shift/" + action, {
        electronically: !this.toprint,
      });
      if (task.uuid) {
        var fiscal;
        this.alert = "Выполнение отчёта...";
        do {
          var taskcheck = await this.$axios.$get(
            "/api/receipt/status/" + task.uuid
          );
          await sleep(3);
          fiscal = taskcheck.results[0];
          console.log(fiscal);
        } while (!fiscal || fiscal.status == "inProgress");
        if (fiscal.error.code == 0) this.alerttype = "success";
        else this.alerttype = "warning";
        this.alert = fiscal.error.description;
      } else {
        this.alerttype = "success";
        this.alert = "ok";
      }
    },

    async remove(item) {
      if (confirm('Удалить "' + item.title + '"?'))
        await this.$axios.$delete("/api/peripheral/" + item.rowid);
      await this.$fetch();
    },
  },

  async fetch() {
    const hid = this.$route.query.hid || this.$store.state.frame.frame.id || 1;
    this.peripheral = await this.$axios.$get("/api/peripherals/", {
      params: { hid: hid },
    });
  },
};
</script>
