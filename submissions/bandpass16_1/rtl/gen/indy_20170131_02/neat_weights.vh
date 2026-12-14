module neat_hidden_row(input wire [5:0] address, output reg [159:0] weights);
  always @* begin
    case (address)
      6'd0: weights = 160'h163e11d6eeff11ef0069c4233fae22f15f5440f0;
      6'd1: weights = 160'hf1f4ff15dfd2f4113e01fd1e357cbfd4171ef11e;
      6'd2: weights = 160'h210fee1d12e12ce7e35343c3d001032f2020e0fe;
      6'd3: weights = 160'h101b2f202b101c3432e421d2efa0ef1e0e1d1331;
      6'd4: weights = 160'hb21d101110444f0ef01e1bd136e02e2ecf11eb0f;
      6'd5: weights = 160'h22d3e3edb012f02304d11dfc432102dffe4fe11f;
      6'd6: weights = 160'hed105e2f253250dde04b2043ef146f3ff1e00cbe;
      6'd7: weights = 160'h2f0737030303f1c150a75fcd50331e0ba2ffc121;
      6'd8: weights = 160'h2c1dbe3d27214fee030020fdb26b222123f423e0;
      6'd9: weights = 160'hcfd4e4b30231010de10c2e0f125c2aedcde2fd1f;
      6'd10: weights = 160'h31ae031d3eefcf92f0c1e122f095f0ed050b30cb;
      6'd11: weights = 160'hf1f2f3cd06dfbc0dce3b0b3040211ecffeecc1f4;
      6'd12: weights = 160'hcc2237b240124b0d2d10311ffdd32f241f01fca1;
      6'd13: weights = 160'h10d3ce1d07fcf01def2010f1dd6e00bff3ff1611;
      6'd14: weights = 160'hfadf2e1d1221579c11c5fd92faee04012101eaed;
      6'd15: weights = 160'h103230053975404d24af12d01dcef02402131d3d;
      6'd16: weights = 160'hdb312e1d24f0100dee035e0cbd4ddcedcfaf031d;
      6'd17: weights = 160'hf031331b3e413dcdf2d012b2deb6403acff0db21;
      6'd18: weights = 160'hdce704e4de4e0eeb0b29d97b75104bc0bce0dd94;
      6'd19: weights = 160'h10f0e10fe5eff3fff043d1de4e401022c10111db;
      6'd20: weights = 160'h3c221d130efad42f5fd4f51d1a1ed504500f25e3;
      6'd21: weights = 160'h0dfffd30f0ec000e1e3fde6c4f023cf0cebf1ff7;
      6'd22: weights = 160'h4516ef11eccce053200e0f0e1e01ddfe1def0706;
      6'd23: weights = 160'hb11bffebecee2d3cfc1dff45abd19fe45f44fdec;
      6'd24: weights = 160'hf70417f1efdd91ef0dbe0e303f9719bfb4dcba26;
      6'd25: weights = 160'h2d0f001d200111c52de2d003ce01a2ff3410f10d;
      6'd26: weights = 160'he06030610fc22c51216e1f2f04494f30fb1d14cf;
      6'd27: weights = 160'h114c1bf21b5165e215a0f2c2a0eef220e3f55d4d;
      6'd28: weights = 160'h35e30b20f0c0b22fe01fb230542e02da305d1151;
      6'd29: weights = 160'he11247b039ee2df36ce4300dfec59f31e4e1dbdf;
      6'd30: weights = 160'he400a2d5efddbd22d01cd47053123dc0fe2053d3;
      6'd31: weights = 160'h23f0e10d06df10c12020fe1f021f1f0dcec2072d;
      6'd32: weights = 160'h3fd20079410f302260973feda123b25ee7ddb230;
      6'd33: weights = 160'h3e3901ec403bff0fc41c3411f9b2231e39135133;
      6'd34: weights = 160'h12f2f125fbe1e53f0dc0cf60401efef1f0213112;
      6'd35: weights = 160'hbed3f3f300f2f7adfb311d3f127d12e557244eec;
      6'd36: weights = 160'h30b2c1ce01deb1f7c221c7170c3211fe12011522;
      6'd37: weights = 160'h01713c4f7eed0f0de25cf4149ee1623f03de21a4;
      6'd38: weights = 160'hf1f0b3c0b9bde15f6cc7f1fd1d0e92d42cfe0355;
      6'd39: weights = 160'hf019e9fc1d1d1c1ecf39113f9ecfe3213bce5fde;
      6'd40: weights = 160'h141e51e6091ee6410409e3162f9323e02d3f2c21;
      6'd41: weights = 160'h224b0d4f10133e411201f1a0f092e6313f3113e2;
      6'd42: weights = 160'hec12eda2d10f036d1c3f4ecc4e7ff0072fe51f72;
      6'd43: weights = 160'h22feed42fc412422349312efd4e0133334104f1d;
      6'd44: weights = 160'h432bf94fe2dc01040425ffc01339002f9ee9027d;
      6'd45: weights = 160'h103e5414193630140fecee0126be31400b50fbfa;
      6'd46: weights = 160'h07710213fffef973316d7032e7523e4f0d1c0705;
      6'd47: weights = 160'hdfedd43bf6cce0cfdd4dff2fc1452db905dce015;
      6'd48: weights = 160'h31f0ddee1c2ee14762a1d7c61d060515245f3c32;
      6'd49: weights = 160'h00da9fc2a4cae3501c20f15fdf7a9df62c2d0620;
      6'd50: weights = 160'h17dced103fd0cf1224cf04039f4be10bf31fe620;
      6'd51: weights = 160'hef026b2f0924531c23dd324f945f0245735f231b;
      6'd52: weights = 160'hf30cec0ef42720f4965f07d7d7437cfa10202140;
      6'd53: weights = 160'hf02640ef09f1f0e2012012979a0cf0311411f6b0;
      6'd54: weights = 160'hcd2907eff2102f0c00e72f40b20fdf14312d2d01;
      6'd55: weights = 160'h2d1ddf2e430bf2d0f00231ea903d0fdaddbb0301;
      6'd56: weights = 160'h210e19e4e710431f067b020ff02104532be21010;
      6'd57: weights = 160'h11090020051f2c1fc02c1cbd419010013c431ff7;
      6'd58: weights = 160'hede1fad0d01f1132b24d37921d173d0e0000fe74;
      6'd59: weights = 160'h12c0d74e20f10f4a63b2014f1774404d044a9f13;
      6'd60: weights = 160'h1c492f01e13e109e02055b0f007b201301bd1241;
      6'd61: weights = 160'h00f3f1df000410f2900efc016479001bf931e03b;
      6'd62: weights = 160'h2e26301d2d133b7340347bec4f3fd2131c01b722;
      6'd63: weights = 160'h0a49336a1f2f213cb3ee322ed7b23ff2f2e9e924;
      default: weights = 0;
    endcase
  end
endmodule

module neat_deep_row(input wire [5:0] address, output reg [95:0] weights);
  always @* begin
    case (address)
      6'd0: weights = 96'h9cefca490c9ecf2f9c212cca;
      6'd1: weights = 96'h9912ffd9c29df91093b92991;
      6'd2: weights = 96'h9df39e3dfa949a3e9c3d3194;
      6'd3: weights = 96'h2f3e624470ff211030be2920;
      6'd4: weights = 96'h20124235d9212f09619c9901;
      6'd5: weights = 96'hf95f3234e91603f9f0a5cee0;
      6'd6: weights = 96'hf990b019ef939e999d9e99b9;
      6'd7: weights = 96'h231027f3f2c4452f00930f2f;
      6'd8: weights = 96'h32df34d7cbd11c6217addecd;
      6'd9: weights = 96'h3301d191f122f61210424022;
      6'd10: weights = 96'h1149459353e3100312013532;
      6'd11: weights = 96'h329a9e14ea609a9e4b319519;
      6'd12: weights = 96'hfde6bd0ac59cd49f9c99d929;
      6'd13: weights = 96'h9b919919de99999d9999aa99;
      6'd14: weights = 96'h2b9e193cd910da0b40169339;
      6'd15: weights = 96'h99f61d1b9f9949c9d19999a1;
      6'd16: weights = 96'h1903293f2f0c31f92f921d04;
      6'd17: weights = 96'h92920301a099de959dc9d9b9;
      6'd18: weights = 96'haa46292d329b231b909f3cc4;
      6'd19: weights = 96'h1291e196ad2cdbd0553e1ffe;
      6'd20: weights = 96'h11bff229f29199219dd9209f;
      6'd21: weights = 96'h519e91f09a0c999f1dcf9cea;
      6'd22: weights = 96'h134119d1113d113d6f261143;
      6'd23: weights = 96'h3da9e019eeb09c629b5f5290;
      6'd24: weights = 96'hc95bff392030563601405e12;
      6'd25: weights = 96'h91ded4cfc9a70b0fe32e2690;
      6'd26: weights = 96'h3f21112fb29f4e0e9599b9a0;
      6'd27: weights = 96'h13b96090052210f34203314a;
      6'd28: weights = 96'h292b315ce953ff1931129b19;
      6'd29: weights = 96'h33fe04d1614120f30240042a;
      6'd30: weights = 96'h9fb399f9059c9f9f99aade09;
      6'd31: weights = 96'h270ba991400011e519101401;
      6'd32: weights = 96'ha33202cd1e0c0dc42199e944;
      6'd33: weights = 96'hd0d999be315fbbd1cb24353f;
      6'd34: weights = 96'h1993994bbbea9499e99e99c9;
      6'd35: weights = 96'h20bd9e0409f1d69e0e44aff9;
      6'd36: weights = 96'h9ca499f9b6a9b99db99999a9;
      6'd37: weights = 96'hf19a9392ff1f911200d01030;
      6'd38: weights = 96'ha929090a39e9215db2ff2330;
      6'd39: weights = 96'h94490de942202f210050f221;
      default: weights = 0;
    endcase
  end
endmodule
