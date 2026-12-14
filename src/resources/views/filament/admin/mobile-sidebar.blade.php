<script>
    (function () {
        const key = 'lg-sidebar-mobile-auto-closed';
        const media = window.matchMedia('(max-width: 1023px)');
        let attempts = 0;

        function apply() {
            if (!window.Alpine) {
                retry();
                return;
            }

            const store = window.Alpine.store('sidebar');

            if (!store) {
                retry();
                return;
            }

            if (media.matches) {
                if (store.isOpen) {
                    try {
                        localStorage.setItem(key, '1');
                    } catch (error) {
                        // Ignore storage restrictions.
                    }

                    store.isOpen = false;
                }

                return;
            }

            try {
                if (localStorage.getItem(key)) {
                    localStorage.removeItem(key);
                    store.isOpen = true;
                }
            } catch (error) {
                // Ignore storage restrictions.
            }
        }

        function retry() {
            if (attempts++ < 30) {
                setTimeout(apply, 100);
            }
        }

        document.addEventListener('DOMContentLoaded', () => setTimeout(apply, 60));
        document.addEventListener('livewire:navigated', () => setTimeout(apply, 60));
        media.addEventListener('change', apply);
    })();
</script>
