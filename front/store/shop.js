export const state = () => ({
  cart: [],
  cashier: null,
  seller: null,
  order: {
    goods: [],
    payments: [],
    fiscal: [],
    debit: 0,
    credit: 0
  },
  showcart: true,
  options: [],
  allgoods: {},
  tokens: {'sbis':null},
});

export const actions = {
  async load(context, router) {
    var goods = await this.$axios.$get("/api/goods");
    goods = Object.fromEntries(goods.map(e => [e.id, e]));
    context.commit("allgoods", goods);
  },

  async returngoods( { commit, state } ) {

    var order = structuredClone(state.order);

    for (const element of state.order.goods) {
      element.count = - element.count
      order.goods.push(
          element
      )
    };

    order.debit = order.goods.reduce(function(a, b) {
      return a + Math.floor(b.price * b.count * 100) / 100;
    }, 0);

    await this.$axios.$post("/api/checkgood/"+ order.id, order);
    order = await this.$axios.$get("/api/reciept/" + order.id);
    commit("setorder", order);
  },

  async payment({ commit, state }, payment) {
    commit("setpayment", payment)
    var order = state.order;
    await this.$axios.$post("/api/payment/" + order.id, {
      id: order.id,
      payments: order.payments,
      credit: order.credit
    });
    order = await this.$axios.$get("/api/reciept/" + order.id);
    commit("setorder", order);
  },

  async fiscal({ commit, state }, fiscal) {
    var fiscals = [...state.order.fiscal, fiscal];
    await this.$axios.$post("/api/fiscal/" + state.order.id, {
      id: state.order.id,
      fiscal: fiscals
    });
    var order = await this.$axios.$get("/api/reciept/" + state.order.id);
    commit("setorder", order);
  },

  async checkout({ commit, state }) {
    let order = { goods: state.cart, debit: 0 };
    order.debit = order.goods.reduce(function(a, b) {
      return a + Math.floor(b.price * b.count * 100) / 100;
    }, 0);

    if (state.cart.length) {
      var order_id = await this.$axios.$post("/api/checkout/new", order);
      order = await this.$axios.$get("/api/reciept/" + order_id);
      commit("reset");
      commit("setorder", order);
    }
  },

};

export const mutations = {

  setToken(state, {name, value}) {
    state.tokens[name] = value
  },

  set(state, field, value){
    state[field] = value;
  },

  setpayment(state, payment){
    state.order.payments = [...state.order.payments, payment];
    state.order.credit = state.order.payments.reduce(function(a, b) {
      return a + b.ammount;
    }, 0);
  },

  allgoods(state, allgoods) {
    state.allgoods = allgoods;
  },

  addgoods(state, goods) {
    goods.forEach(e=> {state.allgoods[e.id]=e})
  },

  carttoggle(state) {
    state.showcart != state.showcart;
  },

  setorder(state, order) {
    state.order = order;
  },

  reset(state) {
    state.cart = [];
    state.order = {
      goods: [],
      payments: [],
      fiscal: {},
      debit: 0,
      credit: 0
    }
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
      if (element.id == item.id && element.option == item.option) {
        element.count -= count || item.count;
      }
    });
    state.cart = state.cart.filter(element => {
      return element.count > 0;
    });
  }
};
