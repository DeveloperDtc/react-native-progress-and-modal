#include <jni.h>
#include "datacomvn_progressandmodalOnLoad.hpp"

JNIEXPORT jint JNICALL JNI_OnLoad(JavaVM* vm, void*) {
  return margelo::nitro::datacomvn_progressandmodal::initialize(vm);
}
