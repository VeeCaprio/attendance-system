@props(['value'])

<label {{ $attributes->merge(['class' => 'lg-label']) }}>
    {{ $value ?? $slot }}
</label>
