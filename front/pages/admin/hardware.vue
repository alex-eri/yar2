 <template>
  <v-form
    ref="frameform"
    @submit.prevent="submit"
    v-model="valid"
    lazy-validation
  >
    <v-card flat>
      <v-card-actions>
        <v-spacer />
        <v-btn type="submit" color="primary" class="float-right"
          >Сохранить</v-btn
        >
      </v-card-actions>
      <v-text-field
        label="Код установки"
        type="text"
        readonly
        v-model="hardware.serial"
      />

      <v-text-field label="Ключ киоска" type="text" v-model="hardware.hwkey" />
      <v-select
        :items="rotates"
        label="Поворот монитора"
        v-model="hardware.monitor_rotation"
        item-text="label"
        item-value="val"
      ></v-select>

      <v-text-field label="Tач" type="text" v-model="hardware.touch_name" />
      <p>имя или id из `xinput list`</p>
      <v-select
        :items="rotates"
        label="Поворот тач"
        v-model="hardware.touch_rotation"
        item-text="label"
        item-value="val"
      ></v-select>

      <v-text-field
        label="Калибровка тач"
        type="text"
        v-model="hardware.touch_matrix"
      />
    </v-card>
  </v-form>
</template>
<script>
export default {
  layout: "admin",

  name: "hardware",

  data() {
    return {
      valid: false,
      rotates: [
        { label: "Нормально", val: "normal" },
        { label: "Налево", val: "left" },
        { label: "Направо", val: "right" },
        { label: "Перевернуть", val: "inverted" },
      ],

      hardware: {
        id: 1,
        touch_rotation: null,
        monitor_rotation: null,

        serial: null,
        hwkey: null,
        touch_matrix: "1 0 0 0 1 0 0 0 1",
      },
    };
  },

  methods: {
    async submit() {
      this.$refs.frameform.validate();
      this.id = await this.$axios.$post(
        "/api/hardware/" + this.hardware.id,
        this.hardware
      );
      await this.$fetch();
    },
  },

  async fetch() {
    const hid = this.$route.query.hid || this.$store.state.frame.frame.id || 1;

    var hardware = await this.$axios.$get("/api/hardware/" + hid);
    if (hardware) this.hardware = hardware;
  },
};
</script>