within IndustrialControlSystems.LinearSystems.Discrete;
model MultiStepsDelay "Multistep time delay"
  extends LinearSystems.Interfaces.DiscreteBaseBlock;
  parameter Integer N(min=1) = 1 "Number of delay steps (delay N*Ts)";
  parameter Real y_start = 0 "Initial output value";
protected
  discrete Real buffer[N](each start = y_start) "Shift register, buffer[i] = u delayed by i-1 samples";
algorithm
  assert(N>=1,"The number of N steps delay must be positive");
  assert(Ts > 0, "MultiStepsDelay: the sampling time Ts = " + String(Ts) + " s must be greater than 0, so that the delay time N*Ts is greater than 0");

  when sample(0,Ts) then

    for i in 2:N loop
      buffer[i] := pre(buffer[i-1]);
    end for;

    buffer[1] := u;

    y := pre(buffer[N]);

  end when;
  annotation (Icon(graphics={Text(
          extent={{-48,48},{30,-24}},
          lineColor={0,0,0},
          textString="e"), Text(
          extent={{4,50},{44,22}},
          lineColor={0,0,0},
          textString="-sNTs")}),  Documentation(info="
  <HTML>
  <h4>Description</h4>
  <p>
  Discrete-time multi-step delay block.  The block introduces a delay of
  exactly N sampling periods by passing the input signal through a shift
  register of length N.  In the z-domain:
  <pre>
   Y(z) = z^(-N) * U(z)
  </pre>
  which corresponds to a continuous-domain delay of:
  <pre>
   Y(s) = e^(-s*N*Ts) * U(s)
  </pre>
  The implementation maintains an internal buffer array of size N.  At each
  sampling instant the buffer is shifted and the oldest value is presented
  at the output, so the output at instant k is the input sampled at instant k-N.
  N must be at least 1 and the sampling time Ts greater than 0, so that the delay time N*Ts is greater than 0 (assertions); N = 1 behaves as the <code>Delay</code> block.  All buffer elements are
  initialised to <code>y_start</code>.
  </p>
  <h4>Parameters</h4>
  <table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
    <tr><th>Name</th><th>Default</th><th>Description</th></tr>
    <tr><td>Ts</td><td>(from DiscreteBaseBlock)</td><td>Sampling time [s]; must be greater than 0</td></tr>
    <tr><td>N</td><td>1</td><td>Number of delay steps (must be &ge; 1)</td></tr>
    <tr><td>y_start</td><td>0</td><td>Initial value for all buffer elements and output</td></tr>
  </table>
  </HTML>", revisions="<html>
<dl><dt>Industrial Control Systems (v 1.0.0) : April-May 2012</dt>
<dl><dt>List of revisions:</dt>
<p><ul>
<li>11 May 2012 (author: Marco Bonvini)</li>
</ul></p>
<dl><dt><b>Main Authors:</b> <br/></dt>
<dd>Marco Bonvini; &lt;<a href=\"mailto:bonvini@elet.polimi.it\">bonvini@elet.polimi.it</a>&gt;</dd>
<dd>Alberto Leva &lt;<a href=\"mailto:leva@elet.polimi.it\">leva@elet.polimi.it</a>&gt;<br/></dd>
<dd>Politecnico di Milano</dd>
<dd>Dipartimento di Elettronica e Informazione</dd>
<dd>Via Ponzio 34/5</dd>
<dd>20133 Milano - ITALIA -<br/></dd>
<dt><b>Copyright:</b> </dt>
<dd>Copyright &copy; 2010-2026, Marco Bonvini and Alberto Leva (Politecnico di Milano).<br/></dd>
<dd><i>The IndustrialControlSystems package is <b>free</b> software; it can be redistributed and/or modified under the terms of the <a href=\"modelica://IndustrialControlSystems.UserGuide.License\">BSD 3-Clause License</a>.</i><br/></dd>
</dl></html>"),
    __CMP_Evidence(
      schema = "0.1",
      updated = "2026-12-22T00:13:00Z",
      semanticHash = "23493af8f2f263d04210b63e8a61a77cc413140f8bc58a4492ce6670b882e26a",
      effects = {
        __CMP_Effect(
          id = "multidelay-discrete.n-samples",
          provides = {"y"},
          domain = "N = 3; continuous ramp input",
          claims = {
            __CMP_Claim(
              id = "multidelay-discrete.n-samples/z-inverse-n",
              referent = "closed-form",
              statement = "Y(z) = z^-N U(z): on [k Ts, (k+1) Ts) y is the input sampled at (k-N) Ts",
              tolerance = "chk_multi absTol 1e-9; report sec 3.6",
              evidence = "report sec 3.6; Tests.LinearSystems.DiscreteDelay")
          })
      },
      limitations = {"Ts = 0 and N < 1 are refused (assert): the delay time N*Ts must be greater than 0; Ts = 0 is shown by the regression case LinearSystems_DiscreteDelay_Refuse_MultiStepsDelay_Ts_Zero, not by this report"}));
end MultiStepsDelay;
