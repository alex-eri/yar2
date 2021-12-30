export const state = () => ({
    frame:{
        id: 1,
        layout: 'panel_on_bottom',
        theme: 'light',
        colors: {},
        page_home: null
        }
  })


  export const mutations = {
    reset(state, frame) {
      state.frame=frame
    }
  }

