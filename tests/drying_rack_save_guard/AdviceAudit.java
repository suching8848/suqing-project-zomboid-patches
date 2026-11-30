package suqingdryingrack;

import java.lang.annotation.Annotation;
import java.lang.instrument.ClassDefinition;
import java.lang.instrument.Instrumentation;
import java.lang.reflect.Method;
import java.lang.reflect.Proxy;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import net.bytebuddy.ByteBuddy;
import net.bytebuddy.asm.Advice;
import net.bytebuddy.description.method.MethodDescription;
import net.bytebuddy.dynamic.ClassFileLocator;
import net.bytebuddy.jar.asm.ClassReader;
import net.bytebuddy.jar.asm.ClassVisitor;
import net.bytebuddy.jar.asm.MethodVisitor;
import net.bytebuddy.jar.asm.Opcodes;
import net.bytebuddy.matcher.ElementMatcher;
import net.bytebuddy.matcher.ElementMatchers;
import net.bytebuddy.pool.TypePool;
import me.zed_0xff.zombie_buddy.Patch;

public final class AdviceAudit {
    public static void main(String[] args) throws Exception {
        Path pzo = Path.of(args[0]);
        audit(PatchChunkSave.class, "(Ljava/nio/ByteBuffer;Ljava/util/zip/CRC32;Z)Ljava/nio/ByteBuffer;", pzo, 2);
        audit(PatchObjectSave.class, "(Ljava/nio/ByteBuffer;Z)V", pzo, 2);
        audit(PatchRackUnload.class, "(Lzombie/entity/GameEntity;Z)V", pzo, 1);
        audit(PatchRackRegister.class, "(Lzombie/entity/GameEntity;)V", pzo, 2);
    }

    @SuppressWarnings("unchecked")
    private static void audit(Class<?> patchClass, String descriptor, Path pzo, int minimumCalls) throws Exception {
        Patch patch = patchClass.getAnnotation(Patch.class);
        byte[] converted = convert(patchClass);
        Class<?> advice = new ClassLoader(AdviceAudit.class.getClassLoader()) {
            Class<?> loadAdvice() { return defineClass(patchClass.getName(), converted, 0, converted.length); }
        }.loadAdvice();
        List<Map<Integer, Class<?>>> argMaps = new ArrayList<>();
        List<Boolean> exact = new ArrayList<>();
        int args = 0;
        for (Method method : advice.getDeclaredMethods()) {
            if (!method.isAnnotationPresent(Advice.OnMethodEnter.class) && !method.isAnnotationPresent(Advice.OnMethodExit.class)) continue;
            Map<Integer, Class<?>> arguments = new HashMap<>();
            Annotation[][] annotations = method.getParameterAnnotations();
            for (int i = 0; i < annotations.length; i++) {
                for (Annotation annotation : annotations[i]) {
                    if (annotation instanceof Advice.Argument argument) {
                        arguments.put(argument.value(), method.getParameterTypes()[i]);
                        args = Math.max(args, argument.value() + 1);
                    }
                }
            }
            argMaps.add(arguments);
            exact.add(false);
        }
        Class<?> signature = Class.forName("me.zed_0xff.zombie_buddy.PatchEngine$2");
        var constructor = signature.getDeclaredConstructor(boolean.class, boolean.class, List.class, List.class, int.class);
        constructor.setAccessible(true);
        var actual = (ElementMatcher<MethodDescription>) constructor.newInstance(false, patch.strictMatch(), argMaps, exact, args);
        String name = patch.className();
        Path override = pzo.resolve(name.replace('.', '/') + ".class");
        var classes = new HashMap<String, byte[]>();
        classes.put(patchClass.getName(), converted);
        if (Files.isRegularFile(override)) classes.put(name, Files.readAllBytes(override));
        ClassFileLocator locator = new ClassFileLocator.Compound(
            new ClassFileLocator.Simple(classes), new ClassFileLocator.ForFolder(pzo.toFile()),
            ClassFileLocator.ForClassLoader.of(AdviceAudit.class.getClassLoader()));
        TypePool pool = TypePool.Default.of(locator);
        var target = pool.describe(name).resolve();
        var matcher = ElementMatchers.named(patch.methodName()).and(actual);
        var hits = target.getDeclaredMethods().filter(matcher);
        if (hits.size() != 1 || !hits.get(0).getDescriptor().equals(descriptor)) {
            throw new AssertionError(name + " matched " + hits);
        }
        byte[] woven = new ByteBuddy().redefine(target, locator)
            .visit(Advice.to(pool.describe(patchClass.getName()).resolve(), locator).on(matcher)).make().getBytes();
        int[] calls = {0};
        new ClassReader(woven).accept(new ClassVisitor(Opcodes.ASM9) {
            @Override public MethodVisitor visitMethod(int access, String method, String desc, String sig, String[] ex) {
                return new MethodVisitor(Opcodes.ASM9) {
                    @Override public void visitMethodInsn(int op, String owner, String methodCall, String callDesc, boolean itf) {
                        if (owner.equals("suqingdryingrack/RackCapture") && !methodCall.equals("captureFailed")) {
                            if (!method.equals(patch.methodName()) || !desc.equals(descriptor)) throw new AssertionError("unrelated method patched");
                            calls[0]++;
                        }
                    }
                };
            }
        }, ClassReader.SKIP_DEBUG | ClassReader.SKIP_FRAMES);
        if (calls[0] < minimumCalls) throw new AssertionError("missed " + name + " " + patch.methodName());
        System.out.println("PASS ZombieBuddy advice " + name + "." + patch.methodName() + descriptor
            + (Files.isRegularFile(override) ? " (installed PZO override)" : " (stock class)"));
    }

    private static byte[] convert(Class<?> patch) throws Exception {
        final byte[][] bytes = {null};
        Instrumentation recorder = (Instrumentation) Proxy.newProxyInstance(
            AdviceAudit.class.getClassLoader(), new Class<?>[] {Instrumentation.class}, (proxy, method, args) -> {
                if (!method.getName().equals("redefineClasses")) throw new UnsupportedOperationException(method.getName());
                ClassDefinition[] definitions = (ClassDefinition[]) args[0];
                bytes[0] = definitions[0].getDefinitionClassFile();
                return null;
            });
        Class<?> transformer = Class.forName("me.zed_0xff.zombie_buddy.PatchTransformer");
        var convert = transformer.getDeclaredMethod("transformPatchClass", Class.class, Instrumentation.class, int.class, boolean.class);
        convert.setAccessible(true);
        convert.invoke(null, patch, recorder, 0, false);
        if (bytes[0] == null) throw new AssertionError("ZombieBuddy did not convert " + patch.getName());
        return bytes[0];
    }
}
