// Y7 KRD — IL2CPP bridge for 8 Ball Pool (Unity / ARM64)
// 8 Ball Pool iOS is a Unity title compiled with IL2CPP, so the game logic lives
// in GameAssembly.dylib. Nothing here is a magic offset: every class/method is
// resolved BY NAME at runtime through the IL2CPP export table.
// If a name is wrong for your game version, the function returns NULL and the
// feature just stays off -- it never crashes.

#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#include <dlfcn.h>

typedef struct Y7Il2CppDomain Y7Il2CppDomain;
typedef struct Y7Il2CppAssembly Y7Il2CppAssembly;
typedef struct Y7Il2CppImage Y7Il2CppImage;
typedef struct Y7Il2CppClass Y7Il2CppClass;
typedef struct Y7Il2CppMethod Y7Il2CppMethod;

typedef Y7Il2CppDomain *(*fn_domain_get)(void);
typedef const Y7Il2CppAssembly **(*fn_domain_get_assemblies)(const Y7Il2CppDomain *, size_t *);
typedef Y7Il2CppImage *(*fn_assembly_get_image)(const Y7Il2CppAssembly *);
typedef const char *(*fn_image_get_name)(const Y7Il2CppImage *);
typedef Y7Il2CppClass *(*fn_class_from_name)(const Y7Il2CppImage *, const char *, const char *);
typedef Y7Il2CppMethod *(*fn_class_get_method_from_name)(Y7Il2CppClass *, const char *, int);
typedef void *(*fn_method_get_pointer)(const Y7Il2CppMethod *);
typedef const char *(*fn_method_get_name)(const Y7Il2CppMethod *);
typedef Y7Il2CppClass *(*fn_class_get_parent)(Y7Il2CppClass *);
typedef const char *(*fn_class_get_name)(Y7Il2CppClass *);
typedef void *(*fn_class_get_static_field_data)(Y7Il2CppClass *);
typedef void *(*fn_domain_assembly_open)(const Y7Il2CppDomain *, const char *);
typedef int (*fn_image_class_count)(const Y7Il2CppImage *);
typedef Y7Il2CppClass *(*fn_image_get_class)(const Y7Il2CppImage *, int);
typedef void *(*fn_class_get_fields)(Y7Il2CppClass *, void **);
typedef const char *(*fn_field_get_name)(void *);
typedef int (*fn_field_get_offset)(void *);

#define Y7SYM(name) ((void *)dlsym(RTLD_DEFAULT, name))

static fn_domain_get                     p_domain_get;
static fn_domain_get_assemblies          p_domain_get_assemblies;
static fn_assembly_get_image             p_assembly_get_image;
static fn_image_get_name                 p_image_get_name;
static fn_class_from_name                p_class_from_name;
static fn_class_get_method_from_name     p_class_get_method_from_name;
static fn_method_get_pointer             p_method_get_pointer;
static fn_method_get_name                p_method_get_name;
static fn_class_get_name                 p_class_get_name;
static fn_class_get_static_field_data    p_class_get_static_field_data;
static fn_image_class_count              p_image_class_count;
static fn_image_get_class                p_image_get_class;
static fn_class_get_fields               p_class_get_fields;
static fn_field_get_name                 p_field_get_name;
static fn_field_get_offset               p_field_get_offset;

static BOOL gILReady = NO;

void Y7IL2CPPInit(void) {
    if (gILReady) return;
    p_domain_get                   = (fn_domain_get)Y7SYM("il2cpp_domain_get");
    p_domain_get_assemblies        = (fn_domain_get_assemblies)Y7SYM("il2cpp_domain_get_assemblies");
    p_assembly_get_image           = (fn_assembly_get_image)Y7SYM("il2cpp_assembly_get_image");
    p_image_get_name               = (fn_image_get_name)Y7SYM("il2cpp_image_get_name");
    p_class_from_name              = (fn_class_from_name)Y7SYM("il2cpp_class_from_name");
    p_class_get_method_from_name   = (fn_class_get_method_from_name)Y7SYM("il2cpp_class_get_method_from_name");
    p_method_get_pointer           = (fn_method_get_pointer)Y7SYM("il2cpp_method_get_pointer");
    p_method_get_name              = (fn_method_get_name)Y7SYM("il2cpp_method_get_name");
    p_class_get_name               = (fn_class_get_name)Y7SYM("il2cpp_class_get_name");
    p_class_get_static_field_data  = (fn_class_get_static_field_data)Y7SYM("il2cpp_class_get_static_field_data");
    p_image_class_count            = (fn_image_class_count)Y7SYM("il2cpp_image_class_count");
    p_image_get_class              = (fn_image_get_class)Y7SYM("il2cpp_image_get_class");
    p_class_get_fields             = (fn_class_get_fields)Y7SYM("il2cpp_class_get_fields");
    p_field_get_name               = (fn_field_get_name)Y7SYM("il2cpp_field_get_name");
    p_field_get_offset             = (fn_field_get_offset)Y7SYM("il2cpp_field_get_offset");

    gILReady = (p_domain_get && p_class_from_name && p_class_get_method_from_name);

    if (gILReady) {
        NSLog(@"[Y7KRD] IL2CPP bridge ready");
    } else {
        NSLog(@"[Y7KRD] IL2CPP symbols not found (not a Unity build?)");
    }
}

// Return the GameAssembly image, or NULL.
void *Y7Image(const char *wanted) {
    Y7IL2CPPInit();
    if (!gILReady) return NULL;
    size_t n = 0;
    const Y7Il2CppAssembly **as = p_domain_get_assemblies(p_domain_get(), &n);
    if (!as) return NULL;
    for (size_t i = 0; i < n; i++) {
        Y7Il2CppImage *img = p_assembly_get_image(as[i]);
        const char *nm = p_image_get_name(img);
        if (nm && strcmp(nm, wanted) == 0) return img;
    }
    return NULL;
}

// Resolve a method pointer by name. namespace may be NULL.
void *Y7Method(const char *image, const char *ns, const char *klass, const char *method, int argc) {
    void *img = Y7Image(image ? image : "Assembly-CSharp");
    if (!img) return NULL;
    Y7Il2CppClass *k = p_class_from_name((Y7Il2CppImage *)img, ns, klass);
    if (!k) return NULL;
    Y7Il2CppMethod *m = p_class_get_method_from_name(k, method, argc);
    if (!m) return NULL;
    return p_method_get_pointer(m);
}

// Dump every class name of Assembly-CSharp into a file on the device, so you can
// find the real names for YOUR game version (useful with a rooted/jailbroken device).
void Y7DumpClassNames(NSString *path) {
    void *img = Y7Image("Assembly-CSharp");
    if (!img) { NSLog(@"[Y7KRD] no Assembly-CSharp image"); return; }
    int count = p_image_class_count((Y7Il2CppImage *)img);
    NSMutableString *out = [NSMutableString string];
    for (int i = 0; i < count; i++) {
        Y7Il2CppClass *k = p_image_get_class((Y7Il2CppImage *)img, i);
        if (!k) continue;
        const char *nm = p_class_get_name(k);
        if (nm) [out appendFormat:@"%s\n", nm];
    }
    [out writeToFile:path atomically:YES encoding:NSUTF8StringEncoding error:nil];
    NSLog(@"[Y7KRD] dumped %d classes -> %@", count, path);
}

// Dump method names of one class.
void Y7DumpMethods(NSString *cls, NSString *path) {
    void *img = Y7Image("Assembly-CSharp");
    if (!img) return;
    Y7Il2CppClass *k = p_class_from_name((Y7Il2CppImage *)img, NULL, cls.UTF8String);
    if (!k) { NSLog(@"[Y7KRD] class not found: %@", cls); return; }
    NSMutableString *out = [NSMutableString string];
    // method enumeration via fields API is limited; use reflection-free approach:
    // iterate class methods through il2cpp_class_get_methods when available.
    void *sym = Y7SYM("il2cpp_class_get_methods");
    if (sym) {
        typedef const Y7Il2CppMethod *(*fn_next)(Y7Il2CppClass *, void **);
        fn_next next = (fn_next)sym;
        void *iter = NULL;
        const Y7Il2CppMethod *m;
        while ((m = next(k, &iter))) {
            const char *nm = p_method_get_name(m);
            if (nm) [out appendFormat:@"%s\n", nm];
        }
    }
    [out writeToFile:path atomically:YES encoding:NSUTF8StringEncoding error:nil];
    NSLog(@"[Y7KRD] methods of %@ -> %@", cls, path);
}
