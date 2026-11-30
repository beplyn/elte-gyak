#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct Entry
{
  char *name;
  int number;
};
typedef struct Entry Entry;
void initEntry(Entry *entry, char *name, int number)
{
  entry->name = name;
  entry->number = number;
}

struct PhoneBook
{
  Entry *entries;
  int capacity;
  int size;
};
typedef struct PhoneBook PhoneBook;

int *getNumber(PhoneBook *pb, char *name)
{
  for (int i = 0; i < pb->size; ++i)
  {
    if (strcmp(pb->entries[i].name, name) == 0)
    {
      return &pb->entries[i].number;
    }
  }
  return NULL;
}

void initPhoneBook(PhoneBook *pb)
{
  pb->size = 0;
  pb->capacity = 1;
  pb->entries = malloc(pb->capacity * sizeof(Entry));
}
void setContact(PhoneBook *pb, char *name, int number)
{
  int *num = getNumber(pb, name);
  if (num)
  {
    *num = number;
    return;
  }
  for (int i = 0; i < pb->size; ++i)
  {
    if (strcmp(pb->entries[i].name, name) == 0)
    {
      pb->entries[i].number = number;
      return;
    }
  }

  if (pb->size == pb->capacity)
  {
    pb->capacity *= 2;
    pb->entries = realloc(pb->entries, pb->capacity * sizeof(Entry));
  }

  initEntry(&pb->entries[pb->size], name, number);
  ++pb->size;
}

void PrintPhoneBook(PhoneBook *pb)
{
  for (int i = 0; i < pb->size; ++i)
  {
    printf("%s: %d\n", pb->entries[i].name, pb->entries[i].number);
  }
}
int main(void)
{
  PhoneBook pb;
  initPhoneBook(&pb);

  setContact(&pb, "Bela", 123);
  setContact(&pb, "Geza", 321);
  setContact(&pb, "Bela", 123456);

  int *belaNum = getNumber(&pb, "Bela");

  if (belaNum)
    printf("Bela telefonszama: %d", *belaNum);
}
