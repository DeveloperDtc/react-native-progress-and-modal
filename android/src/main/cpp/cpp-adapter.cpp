#include <jni.h>
#include "progressandmodalOnLoad.hpp"

JNIEXPORT jint JNICALL JNI_OnLoad(JavaVM* vm, void*) {
  return margelo::nitro::progressandmodal::initialize(vm);
}
