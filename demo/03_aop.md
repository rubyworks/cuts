# Aspects

Cuts were designed as the footing for Aspect Oriented Programming. On
top of them this library has a small AOP system.

    require 'cuts/aop'

An aspect is a set of advice. Each advice is a method, and is joined to
the methods it advises by a block that is asked about each one.

    Bracket = Aspect.new do
      join :bracket do |joinpoint|
        joinpoint == :title
      end

      def bracket(target)
        "[" + target.super + "]"
      end
    end

An advice is given a target. Calling `target.super` goes on to the
method itself.

Here is a class with nothing special about it.

    class Book
      def title;  "Walden"; end
      def author; "Thoreau"; end
      def label;  title + " by " + author; end
    end

The aspect is applied to it.

    Book.apply(Bracket)

Now the method joined to is advised, and the others are as they were.

    book = Book.new

    book.title   #=> "[Walden]"
    book.author  #=> "Thoreau"

It makes no difference who calls the method. Here the book calls its
own.

    book.label   #=> "[Walden] by Thoreau"

## Cross-Cutting

The point of an aspect is that one concern can cut across many methods
and many classes. A join block can select by any rule.

    Tracer = Aspect.new do
      def self.log; @log ||= []; end

      join :trace do |joinpoint|
        joinpoint.name.to_s.end_with?('!')
      end

      def trace(target)
        Tracer.log << :called
        target.super
      end
    end

    class Door
      def open!;  :open;   end
      def close!; :closed; end
      def color;  :red;    end
    end

    class Window
      def open!; :ajar; end
    end

    Door.apply(Tracer)
    Window.apply(Tracer)

    Door.new.open!    #=> :open
    Door.new.close!   #=> :closed
    Door.new.color    #=> :red
    Window.new.open!  #=> :ajar

    Tracer.log.size   #=> 3

A class's aspects are carried by a single cut.

    Door.aspects  #=> [Tracer]
    Door.cuts     #=> [Door.cross_cut]
