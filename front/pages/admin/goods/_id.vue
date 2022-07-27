<template>
  <v-form ref="pageform" @submit.prevent="submit" v-model="valid">
    <v-card flat>
      <v-card-actions>
        <h1>
          <span v-if="id == 'new'">Новый товар</span>
          <span v-else
            >Редактирование «{{ page.title }}»<span class="text--secondary">
              #{{ id }}</span
            ></span
          >
        </h1>
        <v-spacer />
        <v-btn type="submit" color="primary" class="float-right"
          >Сохранить</v-btn
        >
      </v-card-actions>

      <v-sheet
        rounded
        elevation="4"
        width="128"
        height="128"
        class="
          overflow-hidden
          float-left
          mx-6
          d-flex
          align-center
          justify-center
        "
      >
        <v-img :src="page.icon" aspect-ratio="1" v-if="page.icon"> </v-img>

        <v-icon v-else x-large class="align-self-center"
          >mdi-basket
        </v-icon></v-sheet
      >

      <v-text-field
        v-model="page.title"
        label="Наименование"
        required
        :rules="[(v) => !!v || 'Обязательно']"
      ></v-text-field>

      <client-only>
        <v-text-field
          v-if="page.icon"
          v-model="page.icon"
          label="Иконка"
          required
          append-icon="mdi-close"
          @click:append="page.icon = null"
        ></v-text-field>

        <v-file-input v-else label="Картинка" @change="setIcon"> </v-file-input>
      </client-only>

      <v-select
        v-model="good.good_type"
        :items="good_types"
        label="Вид товара"
      ></v-select>

      <v-textarea v-model="good.description" label="Описание"></v-textarea>

      <v-text-field
        v-model="good.price"
        v-if="!(['1c','category','sbis'].includes(good.good_type))"
        label="Цена"
        type="number"
        step="0.01"
      ></v-text-field>

      <v-combobox
        v-model="good.options.items"
        label="Модификаторы"
        multiple
        chips
        deletable-chips
        v-if="!(['1c','category','sbis'].includes(good.good_type))"
      ></v-combobox>

      <v-checkbox
        v-model="good.options.required"
        v-if="!(['1c','category','sbis'].includes(good.good_type))"
        label="Обязателен выбор модификатора"
      >
      </v-checkbox>
      <v-checkbox
        v-model="good.options.multiple"
        v-if="!(['1c','category','sbis'].includes(good.good_type))"
        label="Множественный выбор модификатора"
      >
      </v-checkbox>

      <v-select
        :chips="good.options.multiple"
        deletable-chips
        multiple
        v-model="good.options.default"
        v-if="!(['1c','category','sbis'].includes(good.good_type))"
        label="Модификаторы по умолчанию"
        :items="good.options.items"
        @change="defaultoptionchange"
      />

      <v-select
        chips
        multiple
        v-model="good.children"
        item-text="title"
        item-value="id"
        :items="allgoods"
        label="Товар в этой категории"
        v-if="!(['1c','sbis'].includes(good.good_type))"
      ></v-select>
    </v-card>
  </v-form>
</template>
<script>
import DecoupledEditor from "@ckeditor/ckeditor5-build-decoupled-document";

export default {
  layout: "admin",

  name: "admin-good",

  data() {
    return {
      category: null,
      good_types: [
        { value: "category", text: "Категория" },
        { value: "weight", text: "Весовой" },
        { value: "piece", text: "Штучный" },
        { value: "service", text: "Услуга" },
        { value: "sbis", text: "Интеграция СБИС" },
      ],

      page: {
        title: null,
        icon: null,
        type: "good",
      },
      good: {
        description: null,
        price: null,
        enabled: true,
        good_type: "service",
        fid: null,
        barcode: null,
        code: null,
        children: [],
        options: {
          required: false,
          multiple: true,
          items: [],
        },
      },
      allgoods: [],
      valid: false,
    };
  },

  async fetch() {
    if (this.id !== "new") {
      this.page = await this.$axios.$get("/api/page/" + this.id);
      this.good = await this.$axios.$get("/api/good/" + this.id);
      this.allgoods = await this.$axios.$get("/api/goods");
    }
  },

  async asyncData({ params }) {
    const id = params.id;
    return { id };
  },

  methods: {

    defaultoptionchange(v) {
      if (! this.good.options.multiple) {
        v=v.slice(-1)
      }
      this.good.options.default = v
    },

    async submit() {
      this.$refs.pageform.validate();
      if (this.$refs.pageform.value) {
        this.id = await this.$axios.$post("/api/page/" + this.id, this.page);
        this[this.page.type].id = this.id;

        await this.$axios.$post(
          "/api/" + this.page.type + "/" + this.id,
          this[this.page.type]
        );

        await this.$fetch();
      }
    },

    editorReady(editor) {
      editor.ui.view.editable.element.parentElement.insertBefore(
        editor.ui.view.toolbar.element,
        editor.ui.view.editable.element
      );
    },

    uploadfile: async function (file, target, video = false) {
      var self = this;
      if (file) {
        var formData = new FormData();
        formData.append("upload", file, file.name);
        let uploadtype = "";
        if (video) uploadtype = "/video";
        let response = await self.$axios.$post(
          "/upload" + uploadtype,
          formData,
          {}
        );

        if (target == undefined) {
          return response.url;
        }

        if (target.constructor === Array) {
          target.push({ id: response.id, url: response.url });
        } else if (target.constructor === Object) {
          target.url = response.url;
        } else {
          return response.url;
        }
      }
    },

    async setIcon(file) {

      this.page.icon = await this.uploadfile(file)

      return;

      const MAX_WIDTH = 512;
      const MAX_HEIGHT = 512;

      var self = this;
      if (!file) {
        self.page.icon = null;
        return;
      }
      if (file.type == "image/svg+xml") {
        var formData = new FormData();
        formData.append("upload", file, file.name);
        self.$axios
          .$post("/upload", formData, {
            headers: {
              "content-type": "multipart/form-data",
            },
          })
          .then(function (response) {
            self.page.icon = response.url;
          });

        console.log(file);

        return;
      }

      var reader = new FileReader();
      reader.onload = function (e) {
        var img = document.createElement("img");

        img.onload = function (e2) {
          var canvas = document.createElement("canvas");
          //var ctx = canvas.getContext("2d");
          //ctx.drawImage(img, 0, 0);
          var width = img.width;
          var height = img.height;

          var sx = 0,
            sy = 0,
            sWidth = width,
            sHeight = height;

          if (width < height) {
            sWidth = height;
            sx = (width - height) / 2;
          } else {
            sHeight = width;
            sy = (height - width) / 2;
          }

          canvas.width = MAX_WIDTH;
          canvas.height = MAX_HEIGHT;
          var ctx = canvas.getContext("2d");
          ctx.drawImage(
            img,
            sx,
            sy,
            sWidth,
            sHeight,
            0,
            0,
            MAX_WIDTH,
            MAX_HEIGHT
          );
          //var dataurl = canvas.toDataURL("image/png");
          //self.page.icon = dataurl
          //console.log(dataurl)
          canvas.toBlob(function (data) {
            var formData = new FormData();
            formData.append("upload", data, file.name + ".png");
            self.$axios
              .$post("/upload", formData, {
                headers: {
                  "content-type": "multipart/form-data",
                },
              })
              .then(function (response) {
                self.page.icon = response.url;
              });
          });
        };

        img.src = e.target.result;
      };
      reader.readAsDataURL(file);
    },
  },
};
</script>
