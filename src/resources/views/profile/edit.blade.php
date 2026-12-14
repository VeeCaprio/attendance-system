<x-app-layout>
    <div class="lg-page max-w-4xl">
        <div class="mb-6">
            <p class="lg-eyebrow">Account settings</p>
            <h1 class="lg-page-title">Profil Saya</h1>
            <p class="lg-page-subtitle">Perbarui data diri, password, dan preferensi keamanan akun.</p>
        </div>

        <div class="space-y-5">
            <div class="lg-card p-6 sm:p-8">
                <div class="max-w-xl">
                    @include('profile.partials.update-profile-information-form')
                </div>
            </div>

            <div class="lg-card p-6 sm:p-8">
                <div class="max-w-xl">
                    @include('profile.partials.update-password-form')
                </div>
            </div>

            <div class="lg-card lg-modal-host border-rose-400/20 p-6 sm:p-8">
                <div class="max-w-xl">
                    @include('profile.partials.delete-user-form')
                </div>
            </div>
        </div>
    </div>
</x-app-layout>
