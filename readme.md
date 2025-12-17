# PhpExtensionsGuide

Simple example of creating a PHP extension

---

## Explaining

We have `docker-compose.ext.yml` and `./docker/build/Dockerfile` to configure running the extension build inside a Docker container.  
This is required to guarantee matching PHP and C compiler versions.

There is an `ext` directory that contains the extension source code.  
`config.m4` is needed to is needed to tell PHP how to build the extension.
In `hello.c` we create our custom functions.

---

### Connecting PHP API

```c
#include "php.h"
```

- Includes the entire PHP core (Zend Engine + Extensions API). Without it, you cannot write any PHP function in C.

---

### Function Declarations

Next, functions must be declared:

```c
PHP_FUNCTION(hello_world);
PHP_FUNCTION(sum);
```

---

### Arginfo

`arginfo` is function metadata that PHP uses:

- for argument validation  
- for type information (PHP 7+)  
- for Reflection  
- for JIT / optimizer  
- to eliminate warnings  
- for PHP 8+ compatibility

Starting from PHP 8, `arginfo` is effectively mandatory.

---

#### hello_world — function without arguments

```c
ZEND_BEGIN_ARG_INFO_EX(arginfo_hello_world, 0, 0, 0)
ZEND_END_ARG_INFO()
```

| Parameter             | Meaning                    |
| --------------------- | -------------------------- |
| `arginfo_hello_world` | structure name             |
| `0`                   | not a class method         |
| `0`                   | does not return by ref     |
| `0`                   | **minimum arguments = 0**  |

---

#### sum — function with arguments and return type

```c
ZEND_BEGIN_ARG_WITH_RETURN_TYPE_INFO_EX(arginfo_sum, 0, 2, IS_LONG, 0)
    ZEND_ARG_TYPE_INFO(0, a, IS_LONG, 0)
    ZEND_ARG_TYPE_INFO(0, b, IS_LONG, 0)
ZEND_END_ARG_INFO()
```

| Argument      | Meaning                         |
| ------------- | ------------------------------- |
| `arginfo_sum` | arginfo name                    |
| `0`           | not a method                    |
| `2`           | **minimum arguments = 2**       |
| `IS_LONG`     | **return value type**           |
| `0`           | `allow_null = false`            |

---

```c
ZEND_ARG_TYPE_INFO(
    pass_by_ref,
    name,
    type,
    allow_null
)
```

| Parameter | Meaning                |
| --------- | ---------------------- |
| `0`       | pass **by value**      |
| `a`       | argument name          |
| `IS_LONG` | `int`                  |
| `0`       | `null` not allowed     |

---

### Function Table

The extension function table that PHP reads when loading the module.

```c
typedef struct _zend_function_entry {
    const char *fname;
    zend_internal_function_handler handler;
    const struct _zend_arg_info *arg_info;
    uint32_t num_args;
    uint32_t flags;
} zend_function_entry;
```

| Field      | Meaning                |
| ---------- | ---------------------- |
| `fname`    | PHP function name      |
| `handler`  | C function handler     |
| `arg_info` | arginfo metadata       |
| `flags`    | behavior flags         |


`PHP_FE(hello_world, arginfo_hello_world)` — binds the PHP function name `hello_world` to the C function `zif_hello_world`.

---

### Module

```c
/* PHP module description (its "passport") */
zend_module_entry hello_module_entry = {
    STANDARD_MODULE_HEADER,      // Mandatory header: PHP API version and ABI compatibility
    "hello",                     // Extension name (extension=hello, visible in phpinfo)
    hello_functions,             // Exported function table
    NULL,                        // MINIT — called once on PHP startup
    NULL,                        // MSHUTDOWN — called on PHP shutdown
    NULL,                        // RINIT — called on each request start
    NULL,                        // RSHUTDOWN — called after each request
    NULL,                        // MINFO — phpinfo() output
    "0.1",                       // Extension version
    STANDARD_MODULE_PROPERTIES   // Standard module properties (globals, ini, deps)
};

/* Exports get_module() so PHP can discover this module */
ZEND_GET_MODULE(hello)
```

---

### Function Implementations

```c
/* Implementation of PHP function hello_world() */
PHP_FUNCTION(hello_world)
{
    php_printf("Hello from C extension!\n"); // Prints to PHP stdout (like echo)
}

/* Implementation of PHP function sum(int $a, int $b): int */
PHP_FUNCTION(sum)
{
    zend_long a, b; // Variables for PHP arguments (int type)

    ZEND_PARSE_PARAMETERS_START(2, 2) // Expect exactly 2 arguments
        Z_PARAM_LONG(a)              // First argument → a (int)
        Z_PARAM_LONG(b)              // Second argument → b (int)
    ZEND_PARSE_PARAMETERS_END();     // Validation and TypeError on failure

    RETURN_LONG(a + b);              // Return int to PHP
}
```

---

### Docker PHP

In `./docker/php/Dockerfile`:

```dockerfile
RUN echo "extension=/custom-ext/hello.so" \
    > /usr/local/etc/php/conf.d/99-hello.ini
```

- Responsible for enabling our extension in the PHP image. After this, custom functions become available for use.

---

## Run

### Build extension

```bash
make build-ext
```

### Run PHP container

```bash
make up
```

### Build extension and then run PHP container

```bash
make with-build
```

