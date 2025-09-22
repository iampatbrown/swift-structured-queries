@dynamicMemberLookup
public struct ColumnGroup<Root: Table, Values: Table>: _TableColumnExpression
where Values.QueryOutput == Values {
  public typealias Value = Values

  public var _names: [String] { Values.TableColumns.allColumns.map(\.name) }

  public typealias QueryValue = Values

  public static func allColumns(
    keyPath: KeyPath<Root, Values>,
    prefix: String? = nil
  ) -> [any TableColumnExpression] {
    return Values.TableColumns.allColumns.map { column in
      func open<R, V>(
        _ column: some TableColumnExpression<R, V>
      ) -> any TableColumnExpression {
        let keyPath = keyPath.appending(
          path: unsafeDowncast(column.keyPath, to: KeyPath<Values, V.QueryOutput>.self)
        )
        let columnName = prefix.map {
          $0 + column.name.prefix(1).uppercased() + column.name.dropFirst()
        } ?? column.name
        return TableColumn<Root, V>(
          columnName,
          keyPath: keyPath,
          default: column.defaultValue
        )
      }
      return open(column)
    }
  }

  public static func writableColumns(
    keyPath: KeyPath<Root, Values>,
    prefix: String? = nil
  ) -> [any WritableTableColumnExpression] {
    return Values.TableColumns.writableColumns.map { column in
      func open<R, V>(
        _ column: some WritableTableColumnExpression<R, V>
      ) -> any WritableTableColumnExpression {
        let keyPath = keyPath.appending(
          path: unsafeDowncast(column.keyPath, to: KeyPath<Values, V.QueryOutput>.self)
        )
        let columnName = prefix.map {
          $0 + column.name.prefix(1).uppercased() + column.name.dropFirst()
        } ?? column.name
        return TableColumn<Root, V>(
          columnName,
          keyPath: keyPath,
          default: column.defaultValue
        )
      }
      return open(column)
    }
  }

  public let keyPath: KeyPath<Root, Values>
  private let prefix: String?

  public init(keyPath: KeyPath<Root, Values>, prefix: String? = nil) {
    self.keyPath = keyPath
    self.prefix = prefix
  }

  public var queryFragment: QueryFragment {
    ColumnGroup.allColumns(keyPath: keyPath, prefix: prefix).map(\.queryFragment).joined(separator: ", ")
  }

  public subscript<Member>(
    dynamicMember keyPath: KeyPath<Values.TableColumns, TableColumn<Values, Member>>
  ) -> TableColumn<Root, Member> {
    let column = Values.columns[keyPath: keyPath]
    let columnName = prefix.map {
      $0 + column.name.prefix(1).uppercased() + column.name.dropFirst()
    } ?? column.name
    return TableColumn<Root, Member>(
      columnName,
      keyPath: self.keyPath.appending(path: column.keyPath),
      default: column.defaultValue
    )
  }

  public subscript<Member>(
    dynamicMember keyPath: KeyPath<Values.TableColumns, GeneratedColumn<Values, Member>>
  ) -> GeneratedColumn<Root, Member> {
    let column = Values.columns[keyPath: keyPath]
    let columnName = prefix.map {
      $0 + column.name.prefix(1).uppercased() + column.name.dropFirst()
    } ?? column.name
    return GeneratedColumn<Root, Member>(
      columnName,
      keyPath: self.keyPath.appending(path: column.keyPath),
      default: column.defaultValue
    )
  }

  public subscript<Member>(
    dynamicMember keyPath: KeyPath<Values.TableColumns, ColumnGroup<Values, Member>>
  ) -> ColumnGroup<Root, Member> {
    let column = Values.columns[keyPath: keyPath]
    return ColumnGroup<Root, Member>(
      keyPath: self.keyPath.appending(path: column.keyPath),
      prefix: prefix
    )
  }
}
