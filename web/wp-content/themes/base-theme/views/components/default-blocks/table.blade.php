<div class="overflow-x-auto">
    <table class="mb-6 min-w-full border-collapse {{ $has_fixed_layout ? 'table-fixed' : '' }}">
        @if (!empty($header_cells))
            <thead class="bg-gray-100">
                @foreach ($header_cells as $row)
                    <tr>
                        @foreach ($row as $cell)
                            <th class="border border-gray-300 px-4 py-2 text-left font-semibold text-gray-700">
                                {!! $cell !!}
                            </th>
                        @endforeach
                    </tr>
                @endforeach
            </thead>
        @endif

        <tbody>
            @foreach ($body_cells as $row)
                <tr>
                    @foreach ($row as $cell)
                        <td class="border border-gray-300 px-4 py-2">
                            {!! $cell !!}
                        </td>
                    @endforeach
                </tr>
            @endforeach
        </tbody>
    </table>
</div>
