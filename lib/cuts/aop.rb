require 'cuts/cut'

# Aspect Oriented Programming for Ruby using Cuts.
#
# An aspect holds advice, which are its methods, and for each advice the
# join-points it applies to.
#
#   LogAspect = Aspect.new do
#     join :log do |jp|
#       jp == :x
#     end
#
#     def log(target)
#       result = target.super
#       puts "x gave #{result}"
#       result
#     end
#   end
#
#   class X
#     def x; "x"; end
#   end
#
#   X.apply(LogAspect)
#
# An advice is given a target, and calls <tt>target.super</tt> to go on
# to the next advice and, in the end, to the method itself.
#
class Aspect < Module

  def initialize(&block)
    instance_eval(&block)
    extend self
  end

  # The join-points of each advice, as a Hash of advice name to a list
  # of matches.
  def points
    @points ||= {}
  end

  # Join an advice to the methods the block selects. The block is given
  # a Joinpoint, and returns true if the advice applies to it.
  #
  # TODO Should this accept pattern matches as an alternative to the block too?
  #      Eg. join(name, pattern=nil, &block)
  def join(name, &block)
    (points[name] ||= []) << block
  end

end

# A join-point is a call of a method: the object, its class, the method's
# name and the arguments.
#
# TODO: Can JointPoint and Target be the same class?
class Joinpoint

  # The object the method was called on.
  attr_reader :object

  # The class the aspect was applied to.
  attr_reader :base

  # The name of the method.
  attr_reader :method

  # The arguments of the call.
  attr_reader :args

  # The block is what calls the method itself.
  def initialize(object, base, method, *args, &proceed)
    @object  = object
    @base    = base
    @method  = method
    @args    = args
    @proceed = proceed
  end

  # The name of the method.
  def name
    @method.to_sym
  end

  def ===(match)
    case match
    when Proc
      match.call(self)
    else # Pattern matches (not supported presently)
      match.to_sym == @method.to_sym
    end
  end

  def ==(sym)
    sym.to_sym == @method.to_sym
  end

  # Call the method itself.
  def super
    @proceed.call
  end

  alias_method :call, :super
end

# A target is what an advice is given: the next advice in line, or at
# the end of the line the join-point.
class Target

  def initialize(aspect, advice, *target, &block)
    @aspect = aspect
    @advice = advice
    @target = target
    @block  = block
  end

  # Call the next advice, or the method itself.
  def super
    @aspect.send(@advice, *@target, &@block)
  end

  alias_method :call, :super
end

# The cut that carries a class's aspects. It has a method for each
# method of the class, those defined later included, which calls the
# advice that are joined to it and then the method itself.
#
# Methods that every object has, those of Object and Kernel, are left
# alone.
class CrossCut < Cut

  def initialize(base)
    @advices = {}
    super(base)
    cross_methods.each{ |sym| cross(sym) }
    watch
  end

  # The advice that apply to a method, as a list of aspect and advice
  # name. They are worked out on first use.
  def advices(joinpoint)
    @advices[joinpoint.name] ||= (
      list = []
      base.aspects.each do |aspect|
        aspect.points.each do |advice, matches|
          matches.each do |match|
            list << [aspect, advice] if joinpoint === match
          end
        end
      end
      list
    )
  end

  # Forget which advice apply to which methods. This is done when
  # another aspect is applied.
  def reset
    @advices.clear
  end

  # Define the method that calls a method's advice.
  def cross(sym)
    return if method_defined?(sym, false) || private_method_defined?(sym, false)

    crosscut = self
    base     = self.base

    visibility = (
      if base.private_method_defined?(sym)
        :private
      elsif base.protected_method_defined?(sym)
        :protected
      else
        :public
      end
    )

    define_method(sym) do |*args, **opts, &blk|
      jp = Joinpoint.new(self, base, sym, *args){ super(*args, **opts, &blk) }

      advices = crosscut.advices(jp)

      if advices.empty?
        super(*args, **opts, &blk)
      else
        target = jp
        advices.each do |(aspect, advice)|
          target = Target.new(aspect, advice, target)
        end
        target.call
      end
    end

    __send__(visibility, sym)
  end

private

  # The methods of the class to be crossed: its own and those it
  # inherits, short of Object's.
  def cross_methods
    list = []
    base.ancestors.each do |anc|
      break if anc == Object
      next if Cut === anc
      list.concat(anc.instance_methods(false))
      list.concat(anc.private_instance_methods(false))
    end
    list.uniq
  end

  # Cross methods as they are added to the class.
  def watch
    crosscut = self
    watcher = Module.new do
      define_method(:method_added) do |sym|
        super(sym)
        crosscut.cross(sym) if equal?(crosscut.base)
      end
    end
    base.singleton_class.__send__(:prepend, watcher)
  end

end

# Make the cut that carries a class's aspects.
def cross_cut(klass)
  CrossCut.new(klass)
end

#
class Module

  # The aspects applied to this class, the newest first.
  def aspects; @aspects ||= []; end

  # The cut that carries this class's aspects, if any have been applied.
  attr_reader :cross_cut

  # Apply an aspect to this class.
  def apply(aspect)
    @cross_cut ||= CrossCut.new(self)
    aspects.unshift(aspect)
    @cross_cut.reset
    self
  end

end
