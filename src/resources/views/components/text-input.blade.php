@props(['disabled' => false])

<input @disabled($disabled) {{ $attributes->merge(['class' => 'lg-input']) }}>
