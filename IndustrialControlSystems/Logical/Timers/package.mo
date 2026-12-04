within IndustrialControlSystems.Logical;
package Timers "This package contains various types of timers."
  extends Modelica.Icons.Package;


  annotation (Documentation(
info="
  <HTML>
  <h4>Description</h4>
  <p>
  This package contains sampled-data timer blocks (all sampled with period <em>Ts</em>). All timers share a common interface: a Boolean Set input <em>S</em>, a Boolean Reset
  input <em>R</em>, a real-valued Programmed Value input <em>PV</em> (duration in seconds), and
  a Boolean status output <em>Q</em>. The Reset signal immediately clears the timer regardless
  of its state. Available timer types are:
  </p>
  <ul>
  <li><b>Timer_On</b> &mdash; pulse-type timer: Q becomes true at the rising edge of S and stays
  true for PV seconds, as long as S stays true.</li>
  <li><b>Timer_On_Redge</b> &mdash; as Timer_On, but a rising edge of S is enough: the pulse
  continues if S becomes false.</li>
  <li><b>Timer_OffDelay</b> &mdash; delay timer: Q becomes true PV seconds after the rising edge
  of S, and stays true while S is true (the behaviour that IEC 61131-3 calls an on-delay, TON).</li>
  <li><b>Timer_OffDelay_Redge</b> &mdash; delay timer started by a rising edge of S; the timing
  continues if S becomes false.</li>
  <li><b>Timer_OffDelay_Fedge</b> &mdash; delay timer started by a falling edge of S.</li>
  </ul>
  <p>
  All timers also have a real output <em>tr</em> with the residual time; how it is computed
  differs between the blocks (see each block).
  </p>
  </HTML>", revisions="<html>
</html>"));
end Timers;
