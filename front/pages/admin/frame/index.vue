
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

      <v-select
        :items="layouts"
        label="Компановка"
        v-model="frame.layout"
        required
        item-text="label"
        item-value="val"
      ></v-select>

      <v-select
        :items="themes"
        label="Тема"
        v-model="frame.theme"
        required
        item-text="label"
        item-value="val"
      ></v-select>

      <v-select
        v-model="frame.page_home"
        :items="allpages"
        :menu-props="{ maxHeight: '400' }"
        label="Стартовая страница"
        item-text="title"
        item-value="id"
      ></v-select>

      <v-select
        v-model="frame.screensaver"
        :items="videopages"
        :menu-props="{ maxHeight: '400' }"
        label="Заставка"
        item-text="title"
        item-value="id"
        clearable
      ></v-select>

      <v-text-field
        label="Время бездействия до заставки"
        type="number"
        v-model="frame.savetime"
      />
      <v-text-field
        label="Время перехода на домашнюю после заставки"
        type="number"
        v-model="frame.hometime"
      />

      <v-text-field
        label="Кнопка на заставке"
        type="text"
        v-model="frame.touchmebutton"
      />

      <v-textarea
        solo
        label="Дополнительные стили CSS"
        v-model="frame.extra_css"
      ></v-textarea>
    </v-card>
  </v-form>
</template>
<script>
export default {
  layout: "admin",

  name: "frame",

  data() {
    return {
      valid: false,
      layouts: [
        { label: "Навигация снизу", val: "panel_on_bottom" },
        { label: "Навигация слева", val: "panel_on_left" },
        { label: "Навигация справа", val: "panel_on_right" },
      ],

      themes: [
        { label: "Светлая", val: "light" },
        { label: "Темная", val: "dark" },
      ],

      frame: {
        id: 1,
        layout: "panel_on_bottom",
        theme: "light",
        colors: {},
        page_home: null,
        screensaver: null,
        savetime: 0,
        hometime: 120,
        touchmebutton: "Коснитесь экрана",
        extra_css: "",
      },
      allpages: [],
      videopages: [],
    };
  },

  methods: {
    async submit() {
      this.$refs.frameform.validate();
      this.id = await this.$axios.$post(
        "/api/frame/" + this.frame.id,
        this.frame
      );
      await this.$fetch();
    },
  },

  async fetch() {
    console.log(this)
    const hid = this.$route.query.hid || this.$store.state.frame.frame.id || 1
    this.allpages = await this.$axios.$get("/api/pages");
    this.videopages = this.allpages.filter((page) => page.type == "videopage");
    var frame = await this.$axios.$get("/api/frame/"+hid );
    if (frame) this.frame = frame;
  },
};
</script>