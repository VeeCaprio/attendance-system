<button {{ $attributes->merge(['type' => 'submit', 'class' => 'lg-btn lg-btn-danger']) }}>
    {{ $slot }}
</button>
