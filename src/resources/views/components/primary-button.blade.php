<button {{ $attributes->merge(['type' => 'submit', 'class' => 'lg-btn lg-btn-primary']) }}>
    {{ $slot }}
</button>
