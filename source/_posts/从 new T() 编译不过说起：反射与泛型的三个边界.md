# 从 new T() 编译不过说起：反射与泛型的三个边界





## 一、引子：一句编译错误——“类型形参 T 不能直接实例化”

T 是常用的模板，它可以代表绝大多数的类型，因此被广泛使用在JAVA框架中，但同时，T 的使用也和JAVA本身的类型擦除设计在部分情况下形成了冲突

![image-20261209201159678](img/image-20261209201159678.png)

这是由于类型擦除，相关信息被摸出，编译器无法得知 T 的具体类型，这就导致了没办法知道是否具体的构造函数，没有构造函数就无法进行构造。

那么有没有办法绕过，答案是有的。

##  二、擦除之后的 T 

不同类型的T 在擦除之后有不同的表现形式，

-  <<T>>  被擦除为了 Object
- <<T extend User>> 被擦除为了我们所设置的上界
- List<<T>> 则是被擦除为了 List
- T[] 被擦除为了 Object[]
- 多个上界 <T extends A & B> 只擦第一个 A
- 嵌套的 Map<String, List> 整个擦成 Map；
- 可变参数 T... 擦成 Object[]

我们要意识到擦除到底擦除了什么，擦除事实上就是擦除了运行时的数据，像变量的类数据等等。
注意，是运行时的数据。像一些标识是不会被擦除的，如 MyList extend List<User> ,我们仍然可以通过子类的反射手段来获取到User类型，这是因为子类中有父类的具体标识，User的类型被记录下来了

## 三、造实例的两条路

1. 利用Supplier

   ```java
   public static <T> T create(Supplier<T> factory) { return factory.get(); }
   
   User u = create(User::new);    // T 推断成 User，返回值也是 User
   ```

   通过将构造方式传入了函数中，就不需要去判断T类型，这样就绕开了类型擦除

2. Class，适合框架里只知道类型、拿不到工厂的场合： 

   ```java
   public static <T> T create(Class<T> clazz) throws Exception {    return clazz.getDeclaredConstructor().newInstance(); } 
   User u = create(User.class);
   ```

   原理类似，将class数据当作参数传入函数中，用Class的数据来创建

##  四、反射更严格，不认嵌套类关系：

源码里外部类 new 嵌套类的私有构造器能过，反射走 checkAccess 照样抛 IllegalAccessException，所以还得 setAccessible(true)；顺带提一下 trySetAccessible。

##  五、可变参数的展开陷阱：

Object[] 会被 invoke 当参数列表；想整块传要 (Object) 强转或包一层；基本类型数组不是 Object[]，Integer[] 又不能拆成 int[]。

##  六、模块把最后一道门也关上了：

java.base 的私有成员碰不了，InaccessibleObjectException，要 --add-opens java.base/java.lang=ALL-UNNAMED；顺带说清 exports 和 opens 的区别。