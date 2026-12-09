---
title: 从 new T() 编译不过说起：反射与泛型的三个边界
date: 2026-12-09 20:55:00
tags:
  - Java
  - 泛型
  - 反射
categories:
  - Java
---

## 一、引子：一句编译错误

在泛型类里写 `T t = new T();`，IDE 会直接标红：类型形参 'T' 不能直接实例化。

![image-20261209201159678](从 new T() 编译不过说起：反射与泛型的三个边界/image-20261209201159678.png)



T 是泛型里最常用的类型参数，几乎可以代表任意类型，所以被大量用在框架里。但它和 Java 的类型擦除设计在少数场景下是冲突的：擦除之后，运行时的字节码里没有 T 的具体类型，编译器既不知道要造哪个类，也无从确认它有没有无参构造器，于是干脆在语法层禁止。

这里要提前说清一点：**加上界也不行**。即使写成 `<T extends User>`，`new T()` 依然编译不过——编译器只知道 T 是 User 的某个子类，而 `new User()` 造出来的不是那个子类，类型就不安全了。

那么有没有办法绕过去？有，而且不止一条。

## 二、擦除之后的 T

不同类型的 T，擦除之后留下的痕迹不一样。

- `<T>` 擦成 Object
- `<T extends User>` 擦成上界 User
- `List<T>` 擦成 `List`
- `T[]` 擦成 `Object[]`（有上界时擦成上界数组）
- 多个上界 `<T extends A & B>` 只保留第一个 A，接口那部分靠桥接方法补
- 嵌套的 `Map<String, List<T>>` 整个擦成 `Map`
- 可变参数 `T...` 擦成 `Object[]`

需要想清楚的是擦除到底擦掉了什么：它发生在编译期，把类型参数替换成上界或原始类型，**方法描述符里不再有具体类型**。

但也别理解成"泛型信息全没了"。class 文件的 `Signature` 属性会保留一份泛型签名，所以像 `class UserList extends ArrayList<User>` 这样的子类，运行时依然能通过 `getGenericSuperclass()` 读到 User。这正是反射里 `getGenericType()` 能拿到 `List<User>`、而 `getType()` 只能拿到 `List` 的原因，也是 Spring 的 `ResolvableType` 能工作的前提。

## 三、造实例的两条路

既然不能 `new T()`，就把"怎么造"交给调用方。

**路一：Supplier，最灵活。**

```java
public static <T> T create(Supplier<T> factory) {
    return factory.get();
}

User u  = create(User::new);                  // 无参构造
User u2 = create(() -> new User(1, "张三"));   // 带参构造
```

把构造方式作为参数传进来，方法体里就不需要知道 T 是什么，擦除的影响被绕开了（准确说是被挪到了调用点）。能带构造参数、能指向静态工厂、也不受构造器可见性限制，这是它比 Class 更好用的地方。

**路二：Class，适合框架里只知道类型、拿不到工厂的场合。**

```java
public static <T> T create(Class<T> clazz) throws Exception {
    return clazz.getDeclaredConstructor().newInstance();
}

User u = create(User.class);
```

`Class<T>` 是运行时真实类型信息的入口，所以能造出真正的 T，不需要强转。代价是只能走无参构造；构造器是 private 的话，还得 `setAccessible(true)`。

## 四、反射的访问检查，比编译器更严

一个容易踩的点：源码里能过的访问，反射未必能过。

```java
public class Outer {
    static class Inner {
        private Inner() {}
    }

    void demo() throws Exception {
        Inner direct = new Inner();   // 编译期合法：外部类可访问嵌套类私有成员

        Constructor<Inner> c = Inner.class.getDeclaredConstructor();
        // 不调 setAccessible 就会抛 IllegalAccessException
        c.setAccessible(true);
        Inner byReflect = c.newInstance();
    }
}
```

原因在于这是两套机制：编译期的访问控制认 nest（嵌套类之间互相开放），而反射走的是 `AccessibleObject.checkAccess`，只按修饰符判断，不认 nest 关系。想在运行期进私有成员，就得显式打开；Java 9 之后还有 `trySetAccessible()`，失败只返回 false 不抛异常。

## 五、可变参数的展开陷阱

`Method.invoke(Object obj, Object... args)` 自己就是可变参数，于是传进去的 `Object[]` 会被当成参数列表。

```java
public void f(String... args) {}
public void g(String[] arr) {}
public void h(int... nums) {}

Method f = Varargs.class.getMethod("f", String[].class);
Method g = Varargs.class.getMethod("g", String[].class);
Method h = Varargs.class.getMethod("h", int[].class);

f.invoke(o, new String[]{"x", "y"});        // OK：展开成两个参数，正好喂给 String...
g.invoke(o, (Object) new String[]{"x"});    // OK：整块作为一个参数
g.invoke(o, new String[]{"x"});             // 错：被展开成一个 String，不是 String[]
h.invoke(o, (Object) new int[]{1, 2});      // OK：原生数组只能整体传
h.invoke(o, new Object[]{1, 2});            // 错：Integer[] 不是 int[]
```

还有一层：`int[]`、`long[]` 这类基本类型数组**不是** `Object[]`（数组类型里只有引用类型数组参与协变），所以它不会被展开，只能整块传；而 `Integer[]` 是 `Object[]`，会被展开成多个参数，类型对不上就抛 argument type mismatch。

## 六、模块把最后一道门也关上了

JDK 9 之后又加了一层：模块系统默认只 `exports`，包里的私有成员不允许外部做深度反射。

```java
Field f = String.class.getDeclaredField("value");
f.setAccessible(true);   // JDK 17 抛 InaccessibleObjectException
```

报错大意是 module java.base does not "opens java.lang" to unnamed module。要放开，只能启动时开口子：

```
java --add-opens java.base/java.lang=ALL-UNNAMED Main
```

顺手区分两个参数：`--add-exports` 放开的是编译期可见性（public 类型），`--add-opens` 放开的是运行期深度反射（private 也能进）。这个口子只对本次进程有效，IDEA 里加在 VM options，Maven 里加在 surefire 的 argLine。

## 七、收尾：三道关，各管一段

回头看，泛型在反射面前撞上的其实是三堵墙：

1. **编译期的类型检查**——`new T()`、`new T[]` 直接不许写，绕法是 Supplier 或 Class；
2. **运行期的访问检查**——私有成员要 `setAccessible`，而且它和编译期的 nest 规则不是一套；
3. **模块封装**——JDK 内置类的私有成员，连 `setAccessible` 都会被拦，只能 `--add-opens`。

一句话总结：**泛型安全是编译期的幻觉**，擦除之后类型信息只剩描述符以外的那点签名；而反射做的每一件事，都在跟编译期做的那些保证逐条对账。
