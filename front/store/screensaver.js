export const state = () => ({
    interval: null,
    current_video: 0
})

export const mutations = {

    setInterval(store, interval) {
        if (store.interval) clearInterval(store.interval)
        store.interval = interval
    }
}