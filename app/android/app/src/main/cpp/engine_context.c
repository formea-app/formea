#include <android/looper.h>
#include <jni.h>
#include <stddef.h>

static JavaVM *shared_vm;
static ALooper *main_looper;
static jobject class_loader;

JNIEXPORT jint JNICALL JNI_OnLoad(JavaVM *vm, void *reserved) {
  (void)reserved;
  JNIEnv *env = NULL;
  if ((*vm)->GetEnv(vm, (void **)&env, JNI_VERSION_1_6) != JNI_OK) return JNI_ERR;

  jclass flutter = (*env)->FindClass(env, "io/flutter/embedding/engine/FlutterJNI");
  if (flutter == NULL) return JNI_ERR;
  jclass meta = (*env)->GetObjectClass(env, flutter);
  jmethodID get_loader =
      (*env)->GetMethodID(env, meta, "getClassLoader", "()Ljava/lang/ClassLoader;");
  if (get_loader == NULL) return JNI_ERR;
  jobject loader = (*env)->CallObjectMethod(env, flutter, get_loader);
  if ((*env)->ExceptionCheck(env)) return JNI_ERR;

  shared_vm = vm;
  main_looper = ALooper_forThread();
  class_loader = (*env)->NewGlobalRef(env, loader);
  return JNI_VERSION_1_6;
}

JNIEXPORT JavaVM *irondash_engine_context_get_java_vm(void) { return shared_vm; }

JNIEXPORT jobject irondash_engine_context_get_class_loader(void) { return class_loader; }

JNIEXPORT void *irondash_engine_context_get_main_looper(void) { return main_looper; }
