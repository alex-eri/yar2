export const state = () => ({
  cart: [],
  order: {
    goods: [],
    payments: [],
    fiscal: {},
    debit: 0,
    credit: 0
  },
  showcart: true,
  options: [],
  allgoods: {}
});

export const actions = {
  async load(context) {
    var goods = await this.$axios.$get("/api/goods");
    goods = Object.fromEntries(goods.map(e => [e.id, e]));
    context.commit("allgoods", goods);
  },

  async payment({ commit, state }, payment){
    var order = state.order
    order.payments = [ ...state.order.payments, payment ]

    order.credit = order.payments.reduce(function (a, b) {
      return a + b.ammount;
    }, 0)

    await this.$axios.$post("/api/payment/" + order.id, {id: order.id, payments: order.payments, credit: order.credit })
    order = await this.$axios.$get('/api/reciept/'+order.id)
    commit("setorder", order);
  },

  async fiscal({ commit, state }, fiscal){
    var fiscal = [ ...state.order.fiscal, fiscal ]
    await this.$axios.$post("/api/fiscal/" + state.order.id, {id: state.order.id, fiscal: fiscal })
    var order = await this.$axios.$get('/api/reciept/'+state.order.id)
    commit("setorder", order);
  },

  async checkout({ commit, state }) {
    let order = { goods: state.cart, debit: order.goods.reduce(function (a, b) {
      return a + Math.floor(b.price * b.count * 100) / 100;
    }, 0) };

    if (state.cart.length) {
      var order_id = await this.$axios.$post("/api/checkout/new", order);
      order = await this.$axios.$get('/api/reciept/'+order_id)
      commit("reset");
      commit("setorder", order);
    }
  }
};

export const mutations = {
  allgoods(state, allgoods) {
    state.allgoods = allgoods;
  },

  carttoggle(state) {
    state.showcart != state.showcart;
  },

  setorder(state, order) {
    state.order = order;
  },

  reset(state) {
    state.cart = [];
  },
  add(state, { item, count }) {
    let found = false;

    console.log([item, state.cart]);

    for (const element of state.cart) {
      if (element.id == item.id && element.option == item.option) {
        found = true;
        element.count += count || item.count;
        break;
      }
    }

    if (!found) state.cart.push({ count, ...item });
  },
  remove(state, { item, count }) {
    state.cart.forEach(element => {
      if (element.id == item.id) {
        element.count -= count || item.count;
      }
    });
    state.cart = state.cart.filter(element => {
      return element.count > 0;
    });
  }
};
