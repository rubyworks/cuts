# Cuts and Prepend

When cuts were proposed for Ruby, Matz's answer was a smaller thing: a
way to put a module in front of a class instead of behind it. That
became `Module#prepend`, in Ruby 2.0.

A cut and a prepended module do the same job. Here is one class, done
both ways.

    class WithCut
      def name; "ruby"; end
    end

    cut :Shout < WithCut do
      def name; super.upcase + "!"; end
    end

And the same with `prepend`.

    class WithPrepend
      def name; "ruby"; end
    end

    module ShoutModule
      def name; super.upcase + "!"; end
    end

    class WithPrepend
      prepend ShoutModule
    end

They behave alike.

    WithCut.new.name      #=> "RUBY!"
    WithPrepend.new.name  #=> "RUBY!"

And they are built alike. In both, the module comes before the class
among its ancestors, which is the whole of the trick.

    WithCut.ancestors.first(2)      #=> [Shout, WithCut]
    WithPrepend.ancestors.first(2)  #=> [ShoutModule, WithPrepend]

That is no coincidence. A cut _is_ a module, prepended to its class.

    Shout.class              #=> Cut
    Cut.superclass           #=> Module
    WithCut.include?(Shout)  #=> true

What the cut keeps of the original proposal is that it is a declared
thing: it is made for one class, it says so, and the class can list it.

    Shout.base    #=> WithCut
    WithCut.cuts  #=> [Shout]

A module that is only prepended is not a cut, and is not listed.

    WithPrepend.cuts  #=> []
