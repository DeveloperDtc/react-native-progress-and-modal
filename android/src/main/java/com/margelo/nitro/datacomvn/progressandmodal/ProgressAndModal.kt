package com.margelo.nitro.datacomvn.progressandmodal
  
import com.facebook.proguard.annotations.DoNotStrip

@DoNotStrip
class ProgressAndModal : HybridProgressAndModalSpec() {
  override fun multiply(a: Double, b: Double): Double {
    return a * b
  }
}
