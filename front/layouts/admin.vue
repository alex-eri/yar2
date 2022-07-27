<template>
  <v-app>
    <v-navigation-drawer
      app
      permanent
      mobile-breakpoint="0"
      :mini-variant.sync="$vuetify.breakpoint.smAndDown"
    >
      <v-list dense>
        <v-list-item>
          <v-list-item-avatar tile>
            <v-img src="/logo.svg" contain></v-img>
          </v-list-item-avatar>
          <v-list-item-content>
            <v-list-item-title class="text-h6"> FS:Line </v-list-item-title>
          </v-list-item-content>
        </v-list-item>

        <v-list-item
          v-for="item in menu"
          :key="item.title"
          link
          :to="item.link"
        >
          <v-list-item-icon>
            <v-icon>{{ item.icon }}</v-icon>
          </v-list-item-icon>

          <v-list-item-content>
            <v-list-item-title>{{ item.title }}</v-list-item-title>
          </v-list-item-content>
        </v-list-item>
      </v-list>
    </v-navigation-drawer>
    <v-main>
      <v-container>
        <Nuxt />
      </v-container>
    </v-main>
  </v-app>
</template>

<script>
export default {
  name: "layout-admin",

  middleware: "auth",

  data() {
    return {
      menu: [
        {
          title: "Страницы",
          icon: "mdi-book-open-page-variant",
          link: "/admin/pages",
        },
        { title: "Товары", icon: "mdi-cart", link: "/admin/goods" },
        {
          title: "Чеки",
          icon: "mdi-script-text-outline",
          link: "/admin/shift",
        },
        {
          title: "Оборудование",
          icon: "mdi-cogs",
          link: "/admin/peripheral",
        },
        { title: "Окно", icon: "mdi-application", link: "/admin/frame" },
        { title: "Киоск", icon: "mdi-monitor", link: "/admin/hardware" },
        { title: "Пользователь", icon: "mdi-account", link: "/admin/account" },
        { title: "Выйти", icon: "mdi-logout", link: "/logout" },
      ],
    };
  },

  head() {
    return {
      title: "Админка",
    };
  },
};
</script>
