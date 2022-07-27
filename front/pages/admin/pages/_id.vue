<template>
  <v-form ref="pageform" @submit.prevent="submit" v-model="valid">
    <v-card flat>
      <v-card-actions>
        <h1>
          <span v-if="id == 'new'">Новая страница</span>
          <span v-else>Редактирование #{{ id }}</span>
        </h1>
        <v-spacer />
        <v-btn type="submit" color="primary" class="float-right"
          >Сохранить</v-btn
        >
      </v-card-actions>


          <v-sheet
            rounded="xl"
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
              >mdi-file-document
            </v-icon></v-sheet
          >

      <v-text-field
        v-model="page.title"
        label="Заголовок"
        required
        :rules="[(v) => !!v || 'Обязательно']"
        hint="Начните с пробела если не нужно отображать заголовок на странице"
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

            <v-file-input v-else label="Иконка" @change="setIcon">
            </v-file-input>
          </client-only>

          <v-select
            :items="pagetypes"
            label="Тип страницы"
            v-model="page.type"
            required
            :rules="[(v) => !!v || 'Обязательно']"
            item-text="label"
            item-value="val"
          ></v-select>
      <v-row>
        <v-container v-if="page.type == 'simplepage' && page.id">
          <v-select
            v-model="simplepage.pages"
            :items="allpages"
            :menu-props="{ maxHeight: '400' }"
            label="Навигация"
            multiple
            clearable
            item-text="title"
            item-value="id"
          ></v-select>

          <v-tabs elevation=1 v-model="simplepagetab">
            <v-tab href="#richtext"> Текст </v-tab>

            <v-tab href="#html"> HTML </v-tab>

            <v-tab href="#css"> Фон </v-tab>
          </v-tabs>
          <v-tabs-items v-model="simplepagetab">
            <v-tab-item value="richtext">

              <v-card elevation="4" v-if="simplepagetab == 'richtext'">
                <ckeditor
                  :editor="editor"
                  v-model="simplepage.richtext"
                  :config="editorConfig"
                  @ready="editorReady"
                  :style="simplepage.style"
                  
                ></ckeditor>
              </v-card>

            </v-tab-item>
            <v-tab-item value="html">
              <v-textarea solo v-model="simplepage.richtext" />
            </v-tab-item>

            <v-tab-item value="css">
              <v-row
                ><v-col>
                  <v-text-field
                    v-model="simplepage.style.color"
                    append-icon="mdi-close"
                    @click:append="simplepage.style.color = null"
                    label="Цвет шрифта"
                    hint="# для выбора цвета или стандартные словом. inherit (наследовать из темы) по умолчанию"
                    persistent-hint
                  ></v-text-field>

                  <v-color-picker
                    v-if="
                      simplepage.style.color &&
                      simplepage.style.color.substring(0, 1) == '#'
                    "
                    v-model="simplepage.style.color"
                    mode="hexa"
                    swatches-max-height="200"
                  ></v-color-picker>

                  <v-text-field
                    v-model="simplepage.style.backgroundColor"
                    append-icon="mdi-close"
                    @click:append="
                      simplepage.style.backgroundColor = 'transparent'
                    "
                    label="Цвет фона"
                    hint="# для выбора цвета или стандартные словом. transparent (прозрачный) по умолчанию"
                    persistent-hint
                  ></v-text-field>

                  <v-color-picker
                    v-if="
                      simplepage.style.backgroundColor &&
                      simplepage.style.backgroundColor.substring(0, 1) == '#'
                    "
                    v-model="simplepage.style.backgroundColor"
                    mode="hexa"
                    swatches-max-height="200"
                  ></v-color-picker>

                  <v-text-field
                    v-if="simplepage.style.backgroundImage"
                    v-model="simplepage.style.backgroundImage"
                    label="Фоновая картинка"
                    append-icon="mdi-close"
                    @click:append="simplepage.style.backgroundImage = null"
                  ></v-text-field>

                  <v-file-input
                    v-else
                    label="Фоновая картинка"
                    @change="
                      uploadfile($event).then(function (url) {
                        simplepage.style.backgroundImage = `url(&quot;${url}&quot;)`;
                      })
                    "
                  >
                  </v-file-input>

                  <v-select
                    v-model="simplepage.style.backgroundRepeat"
                    :items="[
                      'repeat',
                      'repeat-x',
                      'repeat-y',
                      'no-repeat',
                      'space',
                      'round',
                    ]"
                    label="Повтор"
                  ></v-select>
                  <v-select
                    v-model="simplepage.style.backgroundSize"
                    :items="['auto', 'cover', 'contain', '50%', '100%', '100% 100%', 'auto 100%',  '200%']"
                    label="Заполнение"
                  ></v-select>
                  <v-select
                    v-model="simplepage.style.backgroundOrigin"
                    :items="[
                      'padding-box',
                      'border-box',
                      'content-box',
                      'inherit',
                    ]"
                    label="Холст"
                  ></v-select>
                  <v-select
                    v-model="simplepage.style.backgroundPosition"
                    :items="[
                      'left top',
                      'left center',
                      'left bottom',
                      'right top',
                      'right center',
                      'right bottom',
                      'center top',
                      'center center',
                      'center bottom',
                    ]"
                    label="Позиция"
                  ></v-select>
                  <!--
              backgroundColor: "transparent",
              backgroundSize: "cover",
              backgroundImage: "none",
              backgroundRepeat: "repeat",
              backgroundOrigin: "border-box",
              backgroundPosition: "center center",-->
                </v-col></v-row
              >
            </v-tab-item>
          </v-tabs-items>

        </v-container>
        <v-container v-if="page.type == 'pdfpage' && page.id">
          <v-text-field
            v-if="pdfpage.url"
            v-model="pdfpage.url"
            label="PDF"
            required
            append-icon="mdi-close"
            @click:append="pdfpage.url = null"
            :rules="[(v) => !!v || 'Обязательно']"
          ></v-text-field>

          <v-file-input
            v-else
            label="PDF"
            @change="uploadfile($event, pdfpage)"
          >
          </v-file-input>
        </v-container>

        <v-container v-if="page.type == 'iframepage' && page.id">
          <v-text-field
            v-model="iframepage.url"
            label="URL"
            required
            append-icon="mdi-close"
            @click:append="iframepage.url = null"
            type="url"
            :rules="[(v) => !!v || 'Обязательно']"
          ></v-text-field>
        </v-container>

        <v-container v-if="page.type == 'gallerypage' && page.id">
          <v-file-input
            label="Добавить фото"
            multiple
            @change="uploadmany($event, gallerypage.urls)"
          >
          </v-file-input>

          <v-container fluid>
            <draggable
              v-model="gallerypage.urls"
              class="d-flex flex-wrap row row--dense"
            >
              <v-col v-for="i in gallerypage.urls" :key="i.id" cols="2">
                <v-card class="mr-2 mb-2">
                  <v-img contain :src="i.url" :alt="'Фото#' + i.id"></v-img>

                  <v-card-actions
                    ><span style="overflow-wrap: anywhere">{{ i.url }}</span
                    ><v-spacer />
                    <v-btn icon @click="array_remove(i, gallerypage.urls)">
                      <v-icon> mdi-close </v-icon></v-btn
                    >
                  </v-card-actions>
                </v-card>
              </v-col>
            </draggable>
          </v-container>
        </v-container>

        <v-container v-if="page.type == 'videopage' && page.id">
          <v-select
            v-model="videopage.pages"
            :items="allpages"
            :menu-props="{ maxHeight: '400' }"
            label="Навигация"
            multiple
            clearable
            item-text="title"
            item-value="id"
          ></v-select>

          <v-file-input
            label="Добавить видео"
            @change="uploadfile($event, videopage.urls, true)"
          >
          </v-file-input>

          <v-container fluid>
            <draggable
              v-model="videopage.urls"
              class="d-flex flex-wrap row row--dense"
            >
              <v-col v-for="i in videopage.urls" :key="i.id" cols="3">
                <v-card class="mr-2 mb-2">
                  <video-player
                    style=""
                    :alt="'Видео#' + i.id"
                    :options="playerOptions"
                    :ref="'videoPlayer' + i.id"
                    @ready="onPlayerReady($event, i.url)"
                  ></video-player>

                  <v-card-actions>
                    <span style="overflow-wrap: anywhere">{{ i.url }}</span
                    ><v-spacer />

                    <v-btn
                      icon
                      @click="reloadvideo('videoPlayer' + i.id, i.url)"
                    >
                      <v-icon> mdi-reload </v-icon></v-btn
                    >

                    <v-btn icon @click="array_remove(i, videopage.urls)">
                      <v-icon> mdi-close </v-icon></v-btn
                    >
                  </v-card-actions>
                </v-card>
              </v-col>
            </draggable>
          </v-container>
        </v-container>
      </v-row>
    </v-card>
  </v-form>
</template>

<script>
//import ClassicEditor from '@ckeditor/ckeditor5-build-classic';
//import '@ckeditor/ckeditor5-build-decoupled-document/build/translations/ru-ru'

import DecoupledEditor from "@ckeditor/ckeditor5-build-decoupled-document";
// import MediaEmbed from '@ckeditor/ckeditor5-media-embed/src/mediaembed';

//import DecoupledEditor from '~/ckeditor5/build/ckeditor';

export default {
  layout: "admin",

  name: "admin-page",

  data() {
    return {
      playerOptions: {
        autoplay: false,
        controls: true,
        fluid: true,
        controlBar: {
          timeDivider: true,
          durationDisplay: true,
        },
      },
      simplepagetab: "richtext",
      pagetypes: [
        { label: "Простая", val: "simplepage" },
        { label: "Документ PDF", val: "pdfpage" },
        { label: "Сайт", val: "iframepage" },
        { label: "Галерея", val: "gallerypage" },
        { label: "Видео", val: "videopage" },
        { label: "Проверка COVID-19", val: "coronaqr" },
      ],
      editor: DecoupledEditor,

      editorConfig: {
        mediaEmbed: {
          previewsInData: true,
        },

        simpleUpload: {
          uploadUrl: "/upload",
        },
        ckfinder: {
          uploadUrl: "/upload",
        },

        image: {
          // Configure the available styles.
          styles: ["full", "side", "alignLeft", "alignCenter", "alignRight"],

          // Configure the available image resize options.
          resizeOptions: [
            {
              name: "resizeImage:original",
              label: "Original",
              value: null,
            },
            {
              name: "resizeImage:50",
              label: "50%",
              value: "50",
            },
            {
              name: "resizeImage:75",
              label: "75%",
              value: "75",
            },
          ],

          // You need to configure the image toolbar, too, so it shows the new style
          // buttons as well as the resize buttons.
          toolbar: [
            "imageStyle:side",
            "imageStyle:full",
            "imageStyle:alignLeft",
            "imageStyle:alignCenter",
            "imageStyle:alignRight",
            "|",
            "resizeImage",
            "|",
            "imageTextAlternative",
          ],
        },
      },

      simplepage: {
        richtext: "",
        pages: [],
        style: {
          color: "inherit",
          backgroundColor: "transparent",
          backgroundSize: "cover",
          backgroundImage: "none",
          backgroundRepeat: "repeat",
          backgroundOrigin: "border-box",
          backgroundPosition: "center center",
        },
      },

      page: {
        title: null,
        icon: null,
        type: null,
      },
      pdfpage: {
        id: null,
        url: null,
      },

      iframepage: {
        id: null,
        url: null,
      },
      gallerypage: {
        id: null,
        urls: [],
      },

      videopage: {
        id: null,
        urls: [],
        pages: [],
      },

      allpages: [],
      valid: false,
    };
  },

  async fetch() {
    if (this.id !== "new") {
      this.page = await this.$axios.$get("/api/page/" + this.id);
      var data = await this.$axios.$get(
        "/api/" + this.page.type + "/" + this.id
      );
      if (data) this[this.page.type] = data;
      this.allpages = await this.$axios.$get("/api/pages");
    }
  },

  async asyncData({ params }) {
    const id = params.id;
    return { id };
  },

  methods: {
    onPlayerReady: function (player, source) {
      //const player = this.$refs[player_id][0].player

      const video = {
        withCredentials: false,
        type: "application/x-mpegurl",
        src: source,
      };
      player.reset(); // in IE11 (mode IE10) direct usage of src() when <src> is already set, generated errors,
      player.src(video);
      // this.player.load()
      //player.play()
    },

    reloadvideo: function (player_id, source) {
      const player = this.$refs[player_id][0].player;
      this.onPlayerReady(player, source);
    },
    async submit() {
      this.$refs.pageform.validate();
      console.log(this.$refs.pageform);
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

    editorReady: function (editor) {
      console.log(this);

      console.log(editor.ui.view);

      editor.ui.view.editable.element.parentElement.insertBefore(
        editor.ui.view.toolbar.element,
        editor.ui.view.editable.element
      );

      //this.editorbar=editor.ui.view.toolbar.element.outerHTML
      //this.$refs.editorWrapper.prepend(editor.ui.view.toolbar.element)
    },

    array_remove: function (elem, target) {
      let pos = target.indexOf(elem);
      target.splice(pos, 1);
    },

    uploadmany: async function (files, target) {
      var self = this;
      files.forEach(function (file) {
        self.uploadfile(file, target);
      });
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

    setIcon: function (file) {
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
          var ctx = canvas.getContext("2d");
          ctx.drawImage(img, 0, 0);
          var MAX_WIDTH = 256;
          var MAX_HEIGHT = 256;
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
            formData.append("upload", data, file.name+'.png');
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
