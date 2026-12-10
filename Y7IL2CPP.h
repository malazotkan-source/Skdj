// Y7 KRD — IL2CPP bridge API
#import <Foundation/Foundation.h>

void  Y7IL2CPPInit(void);
void *Y7Image(const char *wanted);
void *Y7Method(const char *image, const char *ns, const char *klass, const char *method, int argc);
void  Y7DumpClassNames(NSString *path);
void  Y7DumpMethods(NSString *cls, NSString *path);
