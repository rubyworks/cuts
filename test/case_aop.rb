module AOPFixtures
  class X
    def x; "x"; end
    def y; "y"; end
    def q; "<" + x + ">"; end
    def sum(a, b: 0); r = a + b; block_given? ? yield(r) : r; end
    private def secret; "s"; end
  end

  EARLY = X.new

  Xa = Aspect.new do
    join :x do |jp|
      jp == :x
    end

    def x(target); '{' + target.super + '}'; end
  end

  X.apply(Xa)

  class Two
    def x; "x"; end
  end

  Inner = Aspect.new do
    join(:wrap){ |jp| jp == :x }
    def wrap(target); '(' + target.super + ')'; end
  end

  Outer = Aspect.new do
    join(:wrap){ |jp| jp.name == :x || jp.name == :later }
    def wrap(target); '[' + target.super + ']'; end
  end

  Two.apply(Outer)
  Two.apply(Inner)

  class Two
    def later; "l"; end
  end
end

testcase Aspect do

  setup do
    @x1 = AOPFixtures::X.new
  end

  context "an aspect applied to a class" do
    test "leaves the class of the object as it is" do
      @x1.class.assert == AOPFixtures::X
    end

    test "leaves the public methods as they are" do
      meths = @x1.public_methods(false).map{ |m| m.to_s }
      meths.assert.include?("y")
      meths.assert.include?("q")
      meths.assert.include?("x")
    end

    test "advises the method joined to" do
      @x1.x.assert == "{x}"
    end

    test "leaves other methods alone" do
      @x1.y.assert == "y"
    end

    test "advises the method when the object calls it itself" do
      @x1.q.assert == "<{x}>"
    end

    test "advises objects made before it was applied" do
      AOPFixtures::EARLY.x.assert == "{x}"
    end

    test "passes on arguments, keywords and block" do
      @x1.sum(1, b: 2).assert == 3
      @x1.sum(1, b: 2){ |r| r * 10 }.assert == 30
    end

    test "keeps private methods private" do
      expect NoMethodError do
        @x1.secret
      end
    end

    test "is listed by the class" do
      AOPFixtures::X.aspects.assert == [AOPFixtures::Xa]
    end

    test "is carried by one cut of the class" do
      AOPFixtures::X.cuts.assert == [AOPFixtures::X.cross_cut]
    end
  end

  context "two aspects" do
    test "are both called, the first applied outermost" do
      AOPFixtures::Two.new.x.assert == "[(x)]"
    end

    test "advise a method defined after they were applied" do
      AOPFixtures::Two.new.later.assert == "[l]"
    end
  end

end
