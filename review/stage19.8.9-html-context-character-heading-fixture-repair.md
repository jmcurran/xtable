# Stage 19.8.9: HTML character-column heading fixture repair

## Diagnosis

Stage 19.8 correctly aligns ordinary HTML column headings using the resolved column alignment. The failing heading belongs to a character column, so its resolved alignment is left.

The Stage 19.8.7 fixture repair incorrectly changed this expectation to right alignment. The renderer output is correct and production code is unchanged.

## Repair

Restore the expected escaped character-column heading to:

```html
<th scope="col" style="text-align: left;">heading &lt;&amp;&gt;&quot;&#39;</th>
```

The runner continues to install the current source package into an isolated temporary R library before executing the script-style tests.
