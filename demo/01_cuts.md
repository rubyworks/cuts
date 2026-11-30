# Cuts

A cut is a transparent subclass. It sits in front of a class, so its
methods are called first, and they reach the class's own with `super`.

    class Greeter
      def greet(name)
        "Hello, #{name}"
      end
    end

    cut :Polite < Greeter do
      def greet(name)
        super + ", and good day to you."
      end
    end

Nothing changes for whoever uses the class. They make a Greeter and get
a Greeter.

    greeter = Greeter.new

    greeter.class  #=> Greeter

But the cut has had its say.

    greeter.greet("Peter")  #=> "Hello, Peter, and good day to you."

The cut is a thing of its own, with a name. It knows what it cuts, and
the class knows its cuts.

    Polite.base   #=> Greeter
    Greeter.cuts  #=> [Polite]

## More Than One

A class can have any number of cuts. The newest is outermost.

    cut :Loud < Greeter do
      def greet(name)
        super.upcase
      end
    end

    Greeter.cuts  #=> [Loud, Polite]

    greeter.greet("Peter")  #=> "HELLO, PETER, AND GOOD DAY TO YOU."

Notice that `greeter` was made before `Loud` was. A cut applies to every
object of the class, whenever it was made, and to objects of subclasses
too.

    class Butler < Greeter
    end

    Butler.new.greet("sir")  #=> "HELLO, SIR, AND GOOD DAY TO YOU."

## Without the Sugar

The `cut :Name < Class` form is a convenience. It makes a `Cut`, and
names it.

    class Counter
      def count; 1; end
    end

    doubled = Cut.new(Counter) do
      def count; super * 2; end
    end

    Counter.new.count  #=> 2
    Counter.cuts       #=> [doubled]

The trick with the symbol does not disturb the ordinary comparison of
symbols.

    (:a < :b)  #=> true
