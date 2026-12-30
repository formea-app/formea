import 'package:board_app/templates/template_builder.dart';
import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_view/board_view.dart' show FlutterTextMeasurer;

typedef Say = String Function(String en, String es);

EditorController blankDocument(
  BoardProfile profile,
  String title,
  ShapeRegistry shapes,
) {
  final c = EditorController(
    document: Document.blank(profile: profile),
    shapes: shapes,
    textMeasurer: FlutterTextMeasurer(),
  );
  c.document.apply(
    Transaction([
      UpdateOp(NodeId.root, {K.title: title}),
    ]),
  );
  return c;
}

const Map<String, Object?> _inherits = {
  K.endMarker: 'triangleOpen',
  K.route: 'elbow',
};

Map<String, Object?> _ends(String? start, String? end) => {
  if (start != null) K.textStart: RichText.plain(start).toJson(),
  if (end != null) K.textEnd: RichText.plain(end).toJson(),
};

void buildUml(TemplateBuilder b, Say t, {required bool tall}) {
  String cls(String name, String attrs, String ops) =>
      '$name\n---\n$attrs\n---\n$ops';
  const w = 236.0;
  const step = 340.0;
  final at = tall
      ? const {
          'user': Vec2(180, 0),
          'customer': Vec2(0, 230),
          'admin': Vec2(360, 230),
          'order': Vec2(0, 470),
          'payment': Vec2(360, 470),
          'item': Vec2(0, 740),
          'product': Vec2(360, 740),
        }
      : const {
          'user': Vec2(1.5 * step, 0),
          'customer': Vec2(step, 240),
          'admin': Vec2(2 * step, 240),
          'payment': Vec2(0, 490),
          'order': Vec2(step, 490),
          'item': Vec2(2 * step, 490),
          'product': Vec2(3 * step, 490),
        };
  NodeId klass(String key, String text, String fill) => b.shape(
    'uml.class',
    at[key]!.x,
    at[key]!.y,
    w: w,
    h: 120,
    text: text,
    props: {K.fill: fill},
  );

  final user = klass(
    'user',
    cls(
      t('User', 'Usuario'),
      t(
        '# id: UUID\n# email: String\n# name: String',
        '# id: UUID\n# correo: String\n# nombre: String',
      ),
      t('+ signIn(): Session\n+ signOut()', '+ entrar(): Sesion\n+ salir()'),
    ),
    '#EFE9FF',
  );
  final customer = klass(
    'customer',
    cls(
      t('Customer', 'Cliente'),
      t(
        '- address: Address\n- points: int',
        '- direccion: Direccion\n- puntos: int',
      ),
      t(
        '+ placeOrder(cart): Order\n+ history(): List<Order>',
        '+ pedir(carrito): Pedido\n+ historial(): List<Pedido>',
      ),
    ),
    '#E6F0FF',
  );
  final admin = klass(
    'admin',
    cls(
      t('Admin', 'Administrador'),
      t('- role: Role', '- rol: Rol'),
      t(
        '+ refund(order: Order)\n+ restock(p: Product)',
        '+ reembolsar(p: Pedido)\n+ reponer(p: Producto)',
      ),
    ),
    '#E6F0FF',
  );
  final order = klass(
    'order',
    cls(
      t('Order', 'Pedido'),
      t(
        '- number: String\n- date: Date\n- status: Status',
        '- numero: String\n- fecha: Fecha\n- estado: Estado',
      ),
      t('+ total(): Money\n+ cancel()', '+ total(): Dinero\n+ cancelar()'),
    ),
    '#E7F7EC',
  );
  final item = klass(
    'item',
    cls(
      t('OrderItem', 'LineaPedido'),
      t('- quantity: int\n- price: Money', '- cantidad: int\n- precio: Dinero'),
      t('+ subtotal(): Money', '+ subtotal(): Dinero'),
    ),
    '#E7F7EC',
  );
  final product = klass(
    'product',
    cls(
      t('Product', 'Producto'),
      t(
        '- sku: String\n- name: String\n- price: Money\n- stock: int',
        '- sku: String\n- nombre: String\n- precio: Dinero\n- stock: int',
      ),
      t('+ isAvailable(): bool', '+ disponible(): bool'),
    ),
    '#FFF4DC',
  );
  final payment = klass(
    'payment',
    cls(
      t('Payment', 'Pago'),
      t(
        '- amount: Money\n- method: Method',
        '- monto: Dinero\n- metodo: Metodo',
      ),
      t('+ authorize(): bool', '+ autorizar(): bool'),
    ),
    '#FFECEC',
  );
  b
    ..link(customer, user, props: _inherits)
    ..link(admin, user, props: _inherits)
    ..link(
      customer,
      order,
      text: t('places', 'realiza'),
      props: {K.endMarker: 'none', ..._ends('1', '0..*')},
    )
    ..link(
      order,
      item,
      text: t('contains', 'contiene'),
      props: {
        K.startMarker: 'diamond',
        K.endMarker: 'none',
        ..._ends(null, '1..*'),
      },
    )
    ..link(
      item,
      product,
      text: t('refers to', 'usa'),
      props: {K.endMarker: 'none', ..._ends(null, '1')},
    )
    ..link(
      order,
      payment,
      text: t('paid by', 'pago'),
      props: {K.endMarker: 'none', ..._ends(null, '0..1')},
    );
}

Map<String, Object?> aiNotesAppAnswer(Say t) => {
  'data': {
    'title': t('Notes app architecture', 'Arquitectura de la app de notas'),
    'nodes': [
      for (final n in [
        ('student', t('Student', 'Alumno'), 'actor', 'devices'),
        ('app', t('Notes app', 'App de notas'), 'round', 'devices'),
        ('local', t('Offline store', 'Base local'), 'cylinder', 'devices'),
        ('auth', t('Sign-in', 'Inicio de sesión'), 'box', 'cloud'),
        ('accounts', t('Accounts', 'Cuentas'), 'cylinder', 'cloud'),
        ('gateway', t('API gateway', 'Puerta de API'), 'box', 'cloud'),
        ('sync', t('Sync service', 'Sincronía'), 'box', 'cloud'),
        ('ai', t('AI assistant', 'Asistente de IA'), 'box', 'cloud'),
        ('db', t('Notes database', 'Base de notas'), 'cylinder', 'cloud'),
        ('model', t('Language model', 'Modelo de lenguaje'), 'cloud', 'cloud'),
      ])
        {
          'id': n.$1,
          'label': n.$2,
          'shape': n.$3,
          'group': n.$4 == 'devices'
              ? t('Devices', 'Dispositivos')
              : t('Cloud', 'Nube'),
        },
    ],
    'edges': [
      for (final e in [
        ('student', 'app', t('writes', 'escribe')),
        ('student', 'auth', t('signs in', 'entra')),
        ('auth', 'accounts', ''),
        ('app', 'local', t('saves', 'guarda')),
        ('local', 'gateway', t('syncs', 'sincroniza')),
        ('gateway', 'sync', ''),
        ('gateway', 'ai', t('asks', 'pregunta')),
        ('sync', 'db', ''),
        ('ai', 'model', t('prompt', 'prompt')),
        ('ai', 'db', t('reads', 'lee')),
      ])
        {'from': e.$1, 'to': e.$2, 'label': e.$3},
    ],
  },
  'remaining': 46,
};
