# cut.rb
# Copyright (c) 2005,2008 Thomas Sawyer
#
# This program is distributed in the hope that it will be useful, but WITHOUT
# ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
# FOR A PARTICULAR PURPOSE.

# = Cut
#
# Cuts are transparent subclasses. They are the basis of
# Cut-based AOP. The general idea of Cut-based AOP is that
# the Cut can serve a clean container for customized advice on
# top of which more sophisticated AOP systems can be built.
#
# == Examples
#
# The basic usage is:
#
#   class X
#     def x; "x"; end
#   end
#
#   cut :Z < X do
#     def x; '{' + super + '}'; end
#   end
#
#   X.new.x  #=> "{x}"
#
# One way to use this in an AOP fashion is to define an aspect as a class
# or function module, and tie it together with the Cut.
#
#   module LogAspect
#     extend self
#     def log(meth, result)
#       ...
#     end
#   end
#
#   cut :Z < X do
#     def x
#       LogAspect.log(:x, r = super)
#       return r
#     end
#   end
#
# == Implementation
#
# Cuts act as a "pre-class". Which depictively is:
#
#   ACut < AClass < ASuperClass
#
# Instantiating AClass effectively instantiates ACut instead,
# but that action is transparent.
#
# A cut is a module that is prepended to its class, with
# <tt>Module#prepend</tt>. Given the following example:
#
#   class Klass
#     def x; "x"; end
#   end
#
#   cut :KlassCut < Klass do
#     def x; '{' + super + '}'; end
#   end
#
# The effect is that of:
#
#   module KlassCut
#     def x; '{' + super + '}'; end
#   end
#
#   class Klass
#     prepend KlassCut
#   end
#
# As it happens, <tt>Module#prepend</tt> is what Ruby took from the
# proposal for cuts. What a cut adds to it is a name for the idea and
# a record: a class knows its cuts, and a cut knows what it cuts.
#
# Before Ruby had +prepend+, this library gave each new object its
# class's cuts with +extend+, which missed objects that already
# existed and those of subclasses.

class Cut < Module

  # Make a cut of a class or module. The block is the body of the cut.
  #
  #   Cut.new(X) do
  #     def x; '{' + super + '}'; end
  #   end
  #
  def initialize(base, &block)
    @base = base
    super(&block)
    base.cuts.unshift(self)
    base.__send__(:prepend, self)
  end

  # The class or module this cut is cut across.
  attr_reader :base

end

class Module
  # The cuts of this class or module, the newest first, which is the
  # order in which they are called.
  def cuts
    @cuts ||= []
  end
end

class Symbol
  # A little trick to simulate the literal syntax of subclassing,
  # <tt>cut :Name < Klass</tt>. It is itself a cut of Symbol, so the
  # comparison of two symbols is as it was.
  Cut.new(self) do
    def <(other)
      if Module === other
        [self, other]
      else
        super
      end
    end
  end
end

module Kernel
  # Cut convenience method.
  #
  #   cut :Z < X do
  #     def x; '{' + super + '}'; end
  #   end
  #
  # With a name, the cut is made a constant of the module it is defined
  # in, or of Object at the toplevel. Without one, as in <tt>cut(X)</tt>,
  # it is anonymous.
  def cut(klass, &block)
    case klass
    when Array
      name, klass = *klass
    else
      name = nil
    end

    cut = Cut.new(klass, &block)

    mod = (Module === self ? self : Object)
    mod.const_set(name, cut) if name  # <<- this is what we don't have in Cut.new

    return cut
  end
end
