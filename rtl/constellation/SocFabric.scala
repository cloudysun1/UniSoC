import chisel3._
import org.chipsalliance.cde.config.Parameters
import freechips.rocketchip.diplomacy.LazyModule
import constellation.channel._
import constellation.router._
import constellation.routing._
import constellation.topology._
import constellation.noc._

object SocFabric extends App {
  implicit val p: Parameters = Parameters.empty
  val Array(cols, rows, dim, depth, vcs, width, combine, torus) = args.map(_.toInt)
  val padded = ((396 + width - 1) / width) * width
  val nodes = if (cols == 1) Seq.fill(5)(0)
    else if (rows == 1) Seq(0, 1, 1, cols - 2, cols - 1)
    else Seq(0, cols - 1, cols - 1, cols * (rows - 1), cols * rows - 1)
  val flows = for (m <- 0 to 1; s <- 2 to 4 if m != 1 || s != 2)
    yield Seq(FlowParams(m,s,0,true), FlowParams(s,m,1,true))
  val config = NoCParams(
    topology = if (torus == 1) UnidirectionalTorus2D(cols,rows) else Mesh2D(cols,rows),
    ingresses = nodes.map(UserIngressParams(_,padded)),
    egresses = nodes.map(UserEgressParams(_,padded)),
    flows = flows.flatten,
    routerParams = _ => UserRouterParams(payloadBits=width, combineSAST=true, combineRCVA=(combine == 1)),
    channelParamGen = (_,_) => UserChannelParams(
      virtualChannelParams = Seq.fill(vcs)(UserVirtualChannelParams(depth)),
      unifiedBuffer=false, useOutputQueues=true),
    routingRelation = NonblockingVirtualSubnetworksRouting(
      if (torus == 1) DimensionOrderedUnidirectionalTorus2DDatelineRouting()
      else Mesh2DDimensionOrderedRouting(dim), 2, vcs/2),
    nocName = "SocFabric")
  val fir = if (width == 396 && cols * rows == 4)
    circt.stage.ChiselStage.emitCHIRRTL(LazyModule(new NoC(config)).module)
  else
    circt.stage.ChiselStage.emitCHIRRTL(new SocWidthAdapter(config))
  java.nio.file.Files.writeString(java.nio.file.Paths.get("NoC.fir"), fir)
}

// Keep the AXI terminal contract independent of physical flit width. Constellation
// inserts IngressWidthWidget and EgressWidthWidget for the integral ratio.
class SocWidthAdapter(config: NoCParams)(implicit p: Parameters) extends Module {
  import chisel3.util._
  class Tx extends Bundle {
    val head = Bool()
    val tail = Bool()
    val payload = UInt(396.W)
    val egress_id = UInt(3.W)
  }
  class Rx extends Bundle {
    val head = Bool()
    val tail = Bool()
    val payload = UInt(396.W)
    val ingress_id = UInt(3.W)
  }
  val io = IO(new Bundle {
    val ingress = Vec(5, Flipped(new Bundle { val flit = Decoupled(new Tx) }))
    val egress = Vec(5, new Bundle { val flit = Decoupled(new Rx) })
    val router_clocks = Vec(4, Input(new Bundle {
      val clock = Clock()
      val reset = Bool()
    }))
  })
  val noc = Module(LazyModule(new NoC(config)).module)
  for (i <- 0 until config.topology.nNodes) {
    noc.io.router_clocks(i).clock := (if (i < 4) io.router_clocks(i).clock else clock)
    noc.io.router_clocks(i).reset := (if (i < 4) io.router_clocks(i).reset else reset.asBool)
  }
  for (i <- 0 until 5) {
    // Hold payload stable until the splitter consumes the last fragment.
    val tx = if (config.ingresses(i).payloadBits > config.routerParams(0).payloadBits)
      Queue(io.ingress(i).flit, 1, pipe=true)
    else io.ingress(i).flit
    val in = noc.io.ingress(i).flit
    in.valid := tx.valid
    tx.ready := in.ready
    in.bits := tx.bits
    val out = noc.io.egress(i).flit
    io.egress(i).flit.valid := out.valid
    out.ready := io.egress(i).flit.ready
    io.egress(i).flit.bits := out.bits
  }
}
