module CutFixtures
  class X
    def x; "x"; end
  end

  Xc = Cut.new(X) do
    def x; '{' + super + '}'; end
  end

  class F
    def f; "f"; end
  end

  cut :G < F do
    def f; '<' + super + '>'; end
  end

  class M
    def f; "f"; end
  end

  cut :A < M do
    def f; '<' + super + '>'; end
  end

  cut :B < M do
    def f; '[' + super + ']'; end
  end

  class Early
    def f; "f"; end
  end

  class Sub < Early
  end

  EARLY = Early.new

  cut :EarlyCut < Early do
    def f; '(' + super + ')'; end
  end
end

testcase Cut do

  context "Cut.new" do
    test "wraps a method of the class" do
      CutFixtures::X.new.x.assert == "{x}"
    end

    test "leaves the class of the object as it is" do
      CutFixtures::X.new.class.assert == CutFixtures::X
    end

    test "knows the class it cuts" do
      CutFixtures::Xc.base.assert == CutFixtures::X
    end

    test "is a module prepended to the class" do
      CutFixtures::X.ancestors.first(2).assert == [CutFixtures::Xc, CutFixtures::X]
    end
  end

  context "literal syntax" do
    test "wraps a method of the class" do
      f = CutFixtures::F.new
      f.f.assert == "<f>"
      f.class.assert == CutFixtures::F
    end

    test "names the cut where it is defined" do
      CutFixtures::G.name.assert == "CutFixtures::G"
    end

    test "can be anonymous" do
      klass = Class.new{ def f; "f"; end }
      c = cut(klass){ def f; super.upcase; end }
      c.name.assert == nil
      klass.new.f.assert == "F"
    end

    test "leaves the comparison of symbols alone" do
      (:a < :b).assert == true
      (:b < :a).assert == false
    end
  end

  context "multiple cuts" do
    test "are called newest first" do
      CutFixtures::M.new.f.assert == "[<f>]"
    end

    test "are listed by the class, newest first" do
      CutFixtures::M.cuts.assert == [CutFixtures::B, CutFixtures::A]
    end

    test "are named" do
      CutFixtures::A.name.assert == "CutFixtures::A"
      CutFixtures::B.name.assert == "CutFixtures::B"
    end
  end

  context "reach" do
    test "applies to objects made before the cut" do
      CutFixtures::EARLY.f.assert == "(f)"
    end

    test "applies to subclasses" do
      CutFixtures::Sub.new.f.assert == "(f)"
    end

    test "is not listed by a subclass as its own" do
      CutFixtures::Sub.cuts.assert == []
    end
  end

end
